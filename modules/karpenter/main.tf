module "karpenter" {
  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "~> 21.0"

  cluster_name = var.cluster_name

  # Controller: EKS Pod Identity (no IRSA annotation needed in GitOps).
  create_pod_identity_association = true
  namespace                       = var.namespace
  service_account                 = var.service_account
  iam_role_name                   = "KarpenterController-${var.cluster_name}"
  iam_role_use_name_prefix        = false

  # Nodes
  node_iam_role_name            = "KarpenterNode-${var.cluster_name}"
  node_iam_role_use_name_prefix = false
  node_iam_role_additional_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }

  # Interruption handling
  queue_name = "Karpenter-${var.cluster_name}"

  tags = var.tags
}
