variable "name" {
  description = "VPC name; by convention the EKS cluster name it serves."
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name used for kubernetes.io/cluster and karpenter.sh/discovery tags."
  type        = string
}

variable "cidr" {
  description = "VPC IPv4 CIDR."
  type        = string
}

variable "azs" {
  description = "Availability zones, e.g. [\"ap-south-1a\", \"ap-south-1b\"]."
  type        = list(string)
}

variable "private_subnets" {
  description = "One private subnet CIDR per AZ (nodes, pods, internal NLB, VPC link, EFS)."
  type        = list(string)
}

variable "public_subnets" {
  description = "One public subnet CIDR per AZ (NAT gateway only)."
  type        = list(string)
}

variable "single_nat_gateway" {
  description = "true for non-prod (one NAT), false for prod (one NAT per AZ)."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
