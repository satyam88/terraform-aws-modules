variable "name" {
  description = "Prefix for all edge resources; by convention the cluster name."
  type        = string
}

variable "zone_id" {
  description = "Route53 zone that holds api.<zone>."
  type        = string
}

variable "zone_name" {
  description = "e.g. aws.cloudcortex.in -> custom domain api.aws.cloudcortex.in"
  type        = string
}

variable "api_subdomain" {
  type    = string
  default = "api"
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  description = "Subnets for the internal NLB and the API Gateway VPC link (one per AZ)."
  type        = list(string)
}

variable "node_security_group_id" {
  description = "EKS node SG (system + Karpenter nodes). Gets ingress on envoy_target_port from the NLB SG."
  type        = string
}

variable "nlb_listener_port" {
  description = "Port the Envoy Gateway listener uses (Gateway 'edge' HTTP:80)."
  type        = number
  default     = 80
}

variable "envoy_target_port" {
  description = "Envoy container port = listener port + 10000 for privileged ports."
  type        = number
  default     = 10080
}

variable "default_throttling" {
  description = "Stage-wide throttling."
  type = object({
    rate_limit  = number
    burst_limit = number
  })
  default = {
    rate_limit  = 100
    burst_limit = 200
  }
}

variable "tenants" {
  description = "Per-tenant routes ANY /<tenant> and ANY /<tenant>/{proxy+} with their own throttling."
  type = map(object({
    rate_limit  = number
    burst_limit = number
  }))
  default = {}
}

variable "enable_default_route" {
  description = "Also route ANY /{proxy+} (tenants not yet listed in var.tenants still work, with default throttling)."
  type        = bool
  default     = true
}

variable "jwt_authorizer" {
  description = "Optional JWT authorizer applied to every route. null = no auth at the edge."
  type = object({
    issuer   = string
    audience = list(string)
  })
  default = null
}

variable "log_retention_days" {
  type    = number
  default = 30
}

variable "tags" {
  type    = map(string)
  default = {}
}
