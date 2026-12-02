# karpenter

Wraps `terraform-aws-modules/eks/aws//modules/karpenter` (v21).

| Object | Name |
|---|---|
| Controller role (Pod Identity, `kube-system/karpenter`) | `KarpenterController-<cluster>` |
| Node role + EKS access entry | `KarpenterNode-<cluster>` |
| Interruption SQS queue (+ EventBridge rules) | `Karpenter-<cluster>` |

GitOps never needs an ARN from here: the EC2NodeClass references the role **name**
`KarpenterNode-<cluster>` and the Helm values use queue name `Karpenter-<cluster>`.
