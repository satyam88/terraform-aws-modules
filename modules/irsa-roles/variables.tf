variable "cluster_name" {
  type = string
}

variable "profile" {
  description = "Environment profile (dev, qa, perf, prod); scopes Secrets Manager access to <profile>/*."
  type        = string
}

variable "oidc_provider_arn" {
  type = string
}

variable "route53_zone_arns" {
  description = "Hosted zones external-dns and cert-manager may change (zone-scoped)."
  type        = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
