resource "aws_route53_zone" "this" {
  name    = var.zone_name
  comment = "Managed by Terraform (aws-infrastructure-stackholder/_global/dns)"
  tags    = var.tags
}
