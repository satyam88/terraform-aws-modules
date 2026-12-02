variable "github_owner" {
  type = string
}

variable "repositories" {
  description = "Repositories (without owner) allowed to assume the Terraform roles."
  type        = list(string)
}

variable "state_bucket_name" {
  description = "S3 bucket holding Terraform state (the plan role gets read/write for lock files)."
  type        = string
}

variable "plan_role_name" {
  type    = string
  default = "github-actions-terraform-plan"
}

variable "apply_role_name" {
  type    = string
  default = "github-actions-terraform-apply"
}

variable "apply_environment" {
  description = "GitHub environment whose jobs may assume the apply role."
  type        = string
  default     = "apply"
}

variable "create_oidc_provider" {
  description = "Set false if the account already has token.actions.githubusercontent.com."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
