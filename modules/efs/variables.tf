variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "vpc_cidr_block" {
  description = "NFS (2049) is allowed from the whole VPC CIDR (nodes and pods)."
  type        = string
}

variable "subnet_ids" {
  description = "One mount target per subnet (one private subnet per AZ)."
  type        = list(string)
}

variable "tags" {
  type    = map(string)
  default = {}
}
