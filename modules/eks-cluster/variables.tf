variable "cluster_name" {
  description = "eks-<profile>-<regioncode>-<NN>, e.g. eks-dev-aps1-01."
  type        = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Private subnets for the control-plane ENIs and the system node group."
  type        = list(string)
}

variable "endpoint_public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint (your workstation / CI). The private endpoint is always on."
  type        = list(string)
}

variable "cluster_admin_arns" {
  description = "IAM principal ARNs (roles/users) that get the AmazonEKSClusterAdminPolicy access entry. Supplied at apply time, never committed."
  type        = list(string)
  default     = []
}

variable "system_node_instance_types" {
  type    = list(string)
  default = ["m7g.large"]
}

variable "system_node_ami_type" {
  description = "Must match the instance architecture (m7g = Graviton = ARM_64)."
  type        = string
  default     = "AL2023_ARM_64_STANDARD"
}

variable "system_node_min_size" {
  type    = number
  default = 2
}

variable "system_node_max_size" {
  type    = number
  default = 3
}

variable "system_node_desired_size" {
  type    = number
  default = 2
}

variable "tags" {
  type    = map(string)
  default = {}
}
