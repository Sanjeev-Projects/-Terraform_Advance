output "application_url" {
  description = "Public URL of this region's application load balancer."
  value       = module.web.application_url
}

output "load_balancer_dns_name" {
  description = "DNS name of this region's load balancer."
  value       = module.web.load_balancer_dns_name
}

output "load_balancer_zone_id" {
  description = "Canonical hosted zone ID of this region's load balancer."
  value       = module.web.load_balancer_zone_id
}

output "autoscaling_group_name" {
  description = "Name of this region's application Auto Scaling group."
  value       = module.web.autoscaling_group_name
}
