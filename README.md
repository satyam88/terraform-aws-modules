# terraform-aws-modules

Reusable Terraform modules for the multi-tenant EKS platform (layer 01). **No state lives here.**
Modules are consumed by [`aws-infrastructure-stackholder`](../aws-infrastructure-stackholder)
via a git tag:

```hcl
module "vpc" {
  source = "git::https://github.com/satyam88/terraform-aws-modules.git//modules/vpc?ref=v0.1.0"
  # ...
}
```

| Module | Wraps | Purpose |
|---|---|---|
| [`vpc`](modules/vpc) | `terraform-aws-modules/vpc/aws` ~> 6.0 | private subnets per AZ (internal-elb + Karpenter tags), NAT-only public subnets |
| [`eks-cluster`](modules/eks-cluster) | `terraform-aws-modules/eks/aws` ~> 21.0 | EKS, access entries, add-ons, tainted system node group, CSI IRSA |
| [`karpenter`](modules/karpenter) | `eks/aws//modules/karpenter` ~> 21.0 | controller Pod Identity, `KarpenterNode-<cluster>`, SQS `Karpenter-<cluster>` |
| [`irsa-roles`](modules/irsa-roles) | `iam/aws//modules/iam-role-for-service-accounts` ~> 6.0 | `<cluster>-<serviceaccount>` roles for LBC, cert-manager, external-dns, ESO |
| [`efs`](modules/efs) | native | encrypted EFS + mount target per AZ |
| [`route53-zone`](modules/route53-zone) | native | delegated zone + name servers |
| [`api-edge`](modules/api-edge) | native | API Gateway HTTP API → VPC link → internal NLB → Envoy (TG port 10080) |
| [`github-oidc`](modules/github-oidc) | native | GitHub OIDC provider + plan / apply roles |

## Requirements

- Terraform >= 1.10 (S3 native locking), AWS provider 6.x.

## Releasing

```bash
git tag v0.1.0 && git push origin v0.1.0
```

Never move a tag. Bump the `?ref=` in the stackholder repo per stack, so environments can be
upgraded one at a time.

## Local checks

```bash
for m in modules/*; do (cd "$m" && terraform init -backend=false -input=false >/dev/null && terraform validate); done
```
