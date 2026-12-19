locals {
  name = "${var.project_name}-${var.environment}"
  tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
  dns_enabled = var.hosted_zone_id != "" && var.domain_name != ""
}

module "primary" {
  source = "../../modules/regional-stack"

  providers = {
    aws = aws.primary
  }

  name                 = "${local.name}-primary"
  vpc_cidr             = var.regions.primary.vpc_cidr
  availability_zones   = var.regions.primary.availability_zones
  public_subnet_cidrs  = var.regions.primary.public_subnet_cidrs
  private_subnet_cidrs = var.regions.primary.private_subnet_cidrs
  instance_type        = var.instance_type
  min_size             = var.min_size
  desired_capacity     = var.desired_capacity
  max_size             = var.max_size
  app_message          = "${var.app_message} (primary)"
  tags                 = local.tags
}

module "secondary" {
  source = "../../modules/regional-stack"

  providers = {
    aws = aws.secondary
  }

  name                 = "${local.name}-secondary"
  vpc_cidr             = var.regions.secondary.vpc_cidr
  availability_zones   = var.regions.secondary.availability_zones
  public_subnet_cidrs  = var.regions.secondary.public_subnet_cidrs
  private_subnet_cidrs = var.regions.secondary.private_subnet_cidrs
  instance_type        = var.instance_type
  min_size             = var.min_size
  desired_capacity     = var.desired_capacity
  max_size             = var.max_size
  app_message          = "${var.app_message} (secondary)"
  tags                 = local.tags
}

resource "aws_route53_health_check" "primary" {
  provider = aws.primary
  count    = local.dns_enabled ? 1 : 0

  fqdn              = module.primary.load_balancer_dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
  tags              = merge(local.tags, { Name = "${local.name}-primary-health" })
}

resource "aws_route53_health_check" "secondary" {
  provider = aws.primary
  count    = local.dns_enabled ? 1 : 0

  fqdn              = module.secondary.load_balancer_dns_name
  port              = 80
  type              = "HTTP"
  resource_path     = "/"
  request_interval  = 30
  failure_threshold = 3
  tags              = merge(local.tags, { Name = "${local.name}-secondary-health" })
}

resource "aws_route53_record" "primary" {
  provider = aws.primary
  count    = local.dns_enabled ? 1 : 0

  zone_id         = var.hosted_zone_id
  name            = var.domain_name
  type            = "A"
  set_identifier  = "primary"
  health_check_id = aws_route53_health_check.primary[0].id

  failover_routing_policy {
    type = "PRIMARY"
  }

  alias {
    name                   = module.primary.load_balancer_dns_name
    zone_id                = module.primary.load_balancer_zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "secondary" {
  provider = aws.primary
  count    = local.dns_enabled ? 1 : 0

  zone_id         = var.hosted_zone_id
  name            = var.domain_name
  type            = "A"
  set_identifier  = "secondary"
  health_check_id = aws_route53_health_check.secondary[0].id

  failover_routing_policy {
    type = "SECONDARY"
  }

  alias {
    name                   = module.secondary.load_balancer_dns_name
    zone_id                = module.secondary.load_balancer_zone_id
    evaluate_target_health = true
  }
}
