output "application_url" {
  description = "DNS URL of the application load balancer."
  value       = "http://${aws_lb.this.dns_name}"
}

output "load_balancer_dns_name" {
  description = "DNS name of the application load balancer."
  value       = aws_lb.this.dns_name
}

output "load_balancer_zone_id" {
  description = "Canonical hosted zone ID of the application load balancer."
  value       = aws_lb.this.zone_id
}

output "autoscaling_group_name" {
  description = "Name of the application Auto Scaling group."
  value       = aws_autoscaling_group.this.name
}
