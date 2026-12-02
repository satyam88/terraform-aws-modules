# vpc

Wraps `terraform-aws-modules/vpc/aws` (~> 6.0).

- One **private** subnet per AZ, tagged `kubernetes.io/role/internal-elb=1`,
  `kubernetes.io/cluster/<cluster>=shared` and `karpenter.sh/discovery=<cluster>`.
- One **public** subnet per AZ that only holds the NAT gateway (no `kubernetes.io/role/elb`
  tag: the platform never creates public load balancers).
- `single_nat_gateway = true` for non-prod, `false` (one NAT per AZ) for prod.

| Output | Meaning |
|---|---|
| `vpc_id`, `vpc_cidr_block` | VPC |
| `private_subnet_ids` | same order as `azs` |
| `private_subnets_by_az` | `{ "ap-south-1a" = "subnet-..." }` |
