# efs

Encrypted EFS file system (elastic throughput, IA after 30 days, AWS Backup on) with one mount
target per private subnet / AZ and a security group allowing NFS 2049 from the VPC CIDR.
Output `efs_id` is written into `clusters/<cluster>/cluster.yaml` and used by the
`efs-sc` StorageClass (EFS CSI dynamic provisioning, access points).
