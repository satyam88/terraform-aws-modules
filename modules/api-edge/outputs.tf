output "target_group_arn" {
  description = "Hand-off to GitOps: TargetGroupBinding envoy-gateway-system/envoy-edge."
  value       = aws_lb_target_group.envoy.arn
}

output "api_url" {
  value = "https://${local.domain}"
}

output "api_id" {
  value = aws_apigatewayv2_api.this.id
}

output "nlb_arn" {
  value = aws_lb.edge.arn
}

output "nlb_security_group_id" {
  value = aws_security_group.nlb.id
}

output "vpc_link_id" {
  value = aws_apigatewayv2_vpc_link.this.id
}

output "access_log_group" {
  value = aws_cloudwatch_log_group.access.name
}
