output "zone_id" {
  value = aws_route53_zone.this.zone_id
}

output "zone_arn" {
  value = aws_route53_zone.this.arn
}

output "zone_name" {
  value = aws_route53_zone.this.name
}

output "name_servers" {
  description = "Create an NS record for zone_name with these values in the parent zone (cloudcortex.in)."
  value       = aws_route53_zone.this.name_servers
}
