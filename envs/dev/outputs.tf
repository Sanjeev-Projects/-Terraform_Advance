output "primary_application_url" {
  description = "Public URL of the primary region's application load balancer."
  value       = module.primary.application_url
}

output "secondary_application_url" {
  description = "Public URL of the secondary region's application load balancer."
  value       = module.secondary.application_url
}

output "failover_domain" {
  description = "DNS failover name, or null when Route 53 failover is not configured."
  value       = local.dns_enabled ? "http://${var.domain_name}" : null
}

output "primary_autoscaling_group_name" {
  description = "Auto Scaling group name in the primary region."
  value       = module.primary.autoscaling_group_name
}

output "secondary_autoscaling_group_name" {
  description = "Auto Scaling group name in the secondary region."
  value       = module.secondary.autoscaling_group_name
}
