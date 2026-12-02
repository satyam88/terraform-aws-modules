output "controller_role_arn" {
  value = module.karpenter.iam_role_arn
}

output "node_role_name" {
  description = "KarpenterNode-<cluster>; referenced by EC2NodeClass.spec.role."
  value       = module.karpenter.node_iam_role_name
}

output "node_role_arn" {
  value = module.karpenter.node_iam_role_arn
}

output "queue_name" {
  description = "Karpenter-<cluster>; Helm value settings.interruptionQueue."
  value       = module.karpenter.queue_name
}
