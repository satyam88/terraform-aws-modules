data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  sm_prefix = "arn:${data.aws_partition.current.partition}:secretsmanager:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:secret"

  # Secrets Manager hierarchy read by External Secrets Operator:
  #   common/*      -> ClusterSecretStore platform-common
  #   <profile>/*   -> ClusterSecretStore platform-profile
  #   <cluster>/*   -> ClusterSecretStore platform-cluster
  eso_secret_arns = [
    "${local.sm_prefix}:common/*",
    "${local.sm_prefix}:${var.profile}/*",
    "${local.sm_prefix}:${var.cluster_name}/*",
  ]

  # Role name = <cluster>-<serviceaccount>; GitOps rebuilds the ARN from the account ID.
  roles = {
    aws-load-balancer-controller = "kube-system"
    cert-manager                 = "cert-manager"
    external-dns                 = "external-dns"
    external-secrets             = "external-secrets"
  }
}

module "irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "~> 6.0"

  for_each = local.roles

  name            = "${var.cluster_name}-${each.key}"
  use_name_prefix = false

  oidc_providers = {
    this = {
      provider_arn               = var.oidc_provider_arn
      namespace_service_accounts = ["${each.value}:${each.key}"]
    }
  }

  attach_load_balancer_controller_policy = each.key == "aws-load-balancer-controller"

  attach_cert_manager_policy    = each.key == "cert-manager"
  cert_manager_hosted_zone_arns = each.key == "cert-manager" ? var.route53_zone_arns : []

  attach_external_dns_policy    = each.key == "external-dns"
  external_dns_hosted_zone_arns = each.key == "external-dns" ? var.route53_zone_arns : []

  attach_external_secrets_policy        = each.key == "external-secrets"
  external_secrets_secrets_manager_arns = each.key == "external-secrets" ? local.eso_secret_arns : []
  external_secrets_ssm_parameter_arns   = []
  external_secrets_kms_key_arns         = []

  tags = var.tags
}
