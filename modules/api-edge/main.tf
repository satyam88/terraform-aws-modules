locals {
  domain = "${var.api_subdomain}.${var.zone_name}"

  tenant_routes = merge([
    for t, _ in var.tenants : {
      "ANY /${t}"          = t
      "ANY /${t}/{proxy+}" = t
    }
  ]...)

  all_routes = merge(
    local.tenant_routes,
    var.enable_default_route ? { "ANY /{proxy+}" = "_default" } : {}
  )
}

# ------------------------------------------------------------------ security groups
# VPC link ENIs --(80)--> internal NLB --(10080)--> Envoy pods (node SG)

resource "aws_security_group" "vpc_link" {
  name        = "${var.name}-apigw-vpclink"
  description = "API Gateway VPC link ENIs"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-apigw-vpclink" })
}

resource "aws_security_group" "nlb" {
  name        = "${var.name}-edge-nlb"
  description = "Internal NLB in front of Envoy Gateway"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = "${var.name}-edge-nlb" })
}

resource "aws_vpc_security_group_egress_rule" "vpc_link_to_nlb" {
  security_group_id            = aws_security_group.vpc_link.id
  referenced_security_group_id = aws_security_group.nlb.id
  ip_protocol                  = "tcp"
  from_port                    = var.nlb_listener_port
  to_port                      = var.nlb_listener_port
  description                  = "VPC link to NLB listener"
}

resource "aws_vpc_security_group_ingress_rule" "nlb_from_vpc_link" {
  security_group_id            = aws_security_group.nlb.id
  referenced_security_group_id = aws_security_group.vpc_link.id
  ip_protocol                  = "tcp"
  from_port                    = var.nlb_listener_port
  to_port                      = var.nlb_listener_port
  description                  = "From API Gateway VPC link"
}

resource "aws_vpc_security_group_egress_rule" "nlb_to_nodes" {
  security_group_id            = aws_security_group.nlb.id
  referenced_security_group_id = var.node_security_group_id
  ip_protocol                  = "tcp"
  from_port                    = var.envoy_target_port
  to_port                      = var.envoy_target_port
  description                  = "NLB to Envoy pods (traffic + health checks)"
}

resource "aws_vpc_security_group_ingress_rule" "nodes_from_nlb" {
  security_group_id            = var.node_security_group_id
  referenced_security_group_id = aws_security_group.nlb.id
  ip_protocol                  = "tcp"
  from_port                    = var.envoy_target_port
  to_port                      = var.envoy_target_port
  description                  = "Edge NLB to Envoy Gateway"
}

# ------------------------------------------------------------------ internal NLB
resource "aws_lb" "edge" {
  name                             = substr("${var.name}-edge", 0, 32)
  internal                         = true
  load_balancer_type               = "network"
  subnets                          = var.private_subnet_ids
  security_groups                  = [aws_security_group.nlb.id]
  enable_cross_zone_load_balancing = true
  tags                             = var.tags
}

resource "aws_lb_target_group" "envoy" {
  # Filled by the AWS Load Balancer Controller through a TargetGroupBinding
  # (envoy-gateway-system/envoy-edge). Terraform never registers targets.
  name                 = substr("${var.name}-envoy", 0, 32)
  vpc_id               = var.vpc_id
  target_type          = "ip"
  protocol             = "TCP"
  port                 = var.envoy_target_port
  deregistration_delay = 30

  health_check {
    protocol            = "TCP"
    port                = "traffic-port"
    interval            = 10
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = var.tags
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.edge.arn
  protocol          = "TCP"
  port              = var.nlb_listener_port

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.envoy.arn
  }
}

# ------------------------------------------------------------------ TLS + DNS
resource "aws_acm_certificate" "api" {
  domain_name       = local.domain
  validation_method = "DNS"
  tags              = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_route53_record" "api_validation" {
  for_each = {
    for o in aws_acm_certificate.api.domain_validation_options : o.domain_name => o
  }

  zone_id         = var.zone_id
  name            = each.value.resource_record_name
  type            = each.value.resource_record_type
  records         = [each.value.resource_record_value]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_acm_certificate_validation" "api" {
  certificate_arn         = aws_acm_certificate.api.arn
  validation_record_fqdns = [for r in aws_route53_record.api_validation : r.fqdn]
}

# ------------------------------------------------------------------ API Gateway
resource "aws_apigatewayv2_vpc_link" "this" {
  name               = "${var.name}-edge"
  subnet_ids         = var.private_subnet_ids
  security_group_ids = [aws_security_group.vpc_link.id]
  tags               = var.tags
}

resource "aws_apigatewayv2_api" "this" {
  name                         = "${var.name}-edge"
  protocol_type                = "HTTP"
  disable_execute_api_endpoint = true
  description                  = "Public edge for ${var.name}: https://${local.domain}/<tenant>/..."
  tags                         = var.tags
}

resource "aws_apigatewayv2_integration" "nlb" {
  api_id                 = aws_apigatewayv2_api.this.id
  integration_type       = "HTTP_PROXY"
  integration_method     = "ANY"
  integration_uri        = aws_lb_listener.http.arn
  connection_type        = "VPC_LINK"
  connection_id          = aws_apigatewayv2_vpc_link.this.id
  payload_format_version = "1.0"
  timeout_milliseconds   = 29000
}

resource "aws_apigatewayv2_authorizer" "jwt" {
  count = var.jwt_authorizer == null ? 0 : 1

  api_id           = aws_apigatewayv2_api.this.id
  name             = "jwt"
  authorizer_type  = "JWT"
  identity_sources = ["$request.header.Authorization"]

  jwt_configuration {
    issuer   = var.jwt_authorizer.issuer
    audience = var.jwt_authorizer.audience
  }
}

resource "aws_apigatewayv2_route" "this" {
  for_each = local.all_routes

  api_id             = aws_apigatewayv2_api.this.id
  route_key          = each.key
  target             = "integrations/${aws_apigatewayv2_integration.nlb.id}"
  authorization_type = var.jwt_authorizer == null ? "NONE" : "JWT"
  authorizer_id      = var.jwt_authorizer == null ? null : aws_apigatewayv2_authorizer.jwt[0].id
}

resource "aws_cloudwatch_log_group" "access" {
  name              = "/aws/apigateway/${var.name}-edge"
  retention_in_days = var.log_retention_days
  tags              = var.tags
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.this.id
  name        = "$default"
  auto_deploy = true

  default_route_settings {
    throttling_rate_limit  = var.default_throttling.rate_limit
    throttling_burst_limit = var.default_throttling.burst_limit
  }

  dynamic "route_settings" {
    for_each = local.tenant_routes
    content {
      route_key              = route_settings.key
      throttling_rate_limit  = var.tenants[route_settings.value].rate_limit
      throttling_burst_limit = var.tenants[route_settings.value].burst_limit
    }
  }

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.access.arn
    format = jsonencode({
      requestId          = "$context.requestId"
      ip                 = "$context.identity.sourceIp"
      requestTime        = "$context.requestTime"
      httpMethod         = "$context.httpMethod"
      path               = "$context.path"
      routeKey           = "$context.routeKey"
      status             = "$context.status"
      protocol           = "$context.protocol"
      responseLength     = "$context.responseLength"
      integrationStatus  = "$context.integrationStatus"
      integrationError   = "$context.integrationErrorMessage"
      latency            = "$context.responseLatency"
      integrationLatency = "$context.integrationLatency"
    })
  }

  depends_on = [aws_apigatewayv2_route.this]
  tags       = var.tags
}

resource "aws_apigatewayv2_domain_name" "api" {
  domain_name = local.domain

  domain_name_configuration {
    certificate_arn = aws_acm_certificate_validation.api.certificate_arn
    endpoint_type   = "REGIONAL"
    security_policy = "TLS_1_2"
  }

  tags = var.tags
}

resource "aws_apigatewayv2_api_mapping" "api" {
  api_id      = aws_apigatewayv2_api.this.id
  domain_name = aws_apigatewayv2_domain_name.api.id
  stage       = aws_apigatewayv2_stage.default.id
}

resource "aws_route53_record" "api" {
  for_each = toset(["A", "AAAA"])

  zone_id = var.zone_id
  name    = local.domain
  type    = each.value

  alias {
    name                   = aws_apigatewayv2_domain_name.api.domain_name_configuration[0].target_domain_name
    zone_id                = aws_apigatewayv2_domain_name.api.domain_name_configuration[0].hosted_zone_id
    evaluate_target_health = false
  }
}
