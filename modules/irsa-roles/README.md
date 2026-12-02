# irsa-roles

IRSA roles for platform controllers, all named **`<cluster>-<serviceaccount>`** so GitOps can
derive `arn:aws:iam::<account_id>:role/<cluster>-<sa>` from `cluster.yaml` instead of copying ARNs.

| Role | ServiceAccount | Permissions |
|---|---|---|
| `<cluster>-aws-load-balancer-controller` | `kube-system/aws-load-balancer-controller` | AWS LBC policy |
| `<cluster>-cert-manager` | `cert-manager/cert-manager` | Route53 DNS-01 on `route53_zone_arns` |
| `<cluster>-external-dns` | `external-dns/external-dns` | Route53 records on `route53_zone_arns` only |
| `<cluster>-external-secrets` | `external-secrets/external-secrets` | Secrets Manager `common/*`, `<profile>/*`, `<cluster>/*` |

Wraps `terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts` (~> 6.0).
