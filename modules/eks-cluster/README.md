# eks-cluster

Wraps `terraform-aws-modules/eks/aws` **v21**.

- Private endpoint always on; public endpoint limited to `endpoint_public_access_cidrs`.
- `authentication_mode = API`. Admins come only from `cluster_admin_arns`
  (`AmazonEKSClusterAdminPolicy`), passed at apply time; the creator gets no implicit admin.
- Add-ons: `vpc-cni` (network policy + prefix delegation), `eks-pod-identity-agent`,
  `kube-proxy`, `coredns` (tolerates `CriticalAddonsOnly`), `aws-ebs-csi-driver` and
  `aws-efs-csi-driver` with IRSA roles `<cluster>-ebs-csi-controller-sa` /
  `<cluster>-efs-csi-controller-sa`.
- One managed node group `system` (m7g.large, AL2023 ARM, on-demand) tainted
  `CriticalAddonsOnly=true:NoSchedule`. Only Argo CD, Karpenter, Kyverno, the AWS Load Balancer
  Controller and the EKS add-ons tolerate it; everything else lands on Karpenter nodes.
- IMDSv2 required, hop limit 1 (pods cannot reach node credentials).
- Node security group tagged `karpenter.sh/discovery=<cluster>`.
