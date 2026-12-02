output "role_arns" {
  description = "Map service account -> role ARN (informational; GitOps derives these from the account ID)."
  value       = { for k, m in module.irsa : k => m.arn }
}

output "role_names" {
  value = { for k, m in module.irsa : k => m.name }
}
