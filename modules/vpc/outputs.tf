output "vpc_id" {
  value = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  value = module.vpc.vpc_cidr_block
}

output "private_subnet_ids" {
  description = "Private subnet IDs, same order as var.azs."
  value       = module.vpc.private_subnets
}

output "public_subnet_ids" {
  value = module.vpc.public_subnets
}

output "private_subnets_by_az" {
  description = "Map AZ -> private subnet ID."
  value       = zipmap(var.azs, module.vpc.private_subnets)
}

output "nat_public_ips" {
  value = module.vpc.nat_public_ips
}
