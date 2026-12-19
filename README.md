# Terraform Advanced Project

An original, modular Terraform example that deploys a sample web application in two AWS regions. It demonstrates reusable modules, isolated development and production state, multi-region provider aliases, optional Route 53 failover, encrypted remote state, and automated Terraform validation.

## Architecture

Each environment deploys the same stack in a primary and secondary region:

```text
                         Route 53 (optional health-checked failover)
                          /                                  \
Primary region:  Internet -> ALB -> private EC2 Auto Scaling group
                                     | NAT Gateway -> Internet
Secondary region: Internet -> ALB -> private EC2 Auto Scaling group
                                     | NAT Gateway -> Internet
```

Each regional stack has a VPC across two Availability Zones, public subnets for an Application Load Balancer, private subnets for EC2 instances, and one NAT Gateway for outbound package updates. When a Route 53 hosted zone and record name are configured, Route 53 health checks direct requests to the secondary region if the primary endpoint becomes unhealthy. Without those DNS inputs, Terraform still deploys both regions and outputs each load balancer URL.

This is a learning deployment, not a production-ready service: the example serves HTTP without TLS, stores no application data, and uses one NAT Gateway per region. A production design should add HTTPS, data replication, observability, backups, and a high-availability NAT strategy.

## Repository layout

```text
bootstrap-state/       Creates the encrypted, versioned S3 state bucket
modules/
  network/             VPC, subnets, routes, and NAT Gateway
  web/                 Security groups, IAM role, ALB, launch template, and ASG
  regional-stack/      Composes network and web modules for one region
envs/
  dev/                 Two-region development environment
  prod/                Two-region production environment
.github/workflows/     Terraform formatting and validation checks
```

## Requirements

- Terraform 1.10 or later (the S3 backend uses native state lockfiles)
- AWS CLI credentials configured for the account
- An AWS identity permitted to create the resources in this project, including VPC, EC2, ELB, Auto Scaling, IAM, S3, Elastic IP, and (if enabled) Route 53 resources

Do not commit AWS credentials, state files, or real `terraform.tfvars` files. The example variable files are safe templates.

## 1. Create the remote state bucket

Choose a globally unique S3 bucket name and create the backend resources once per AWS account:

```sh
cd bootstrap-state
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set a globally unique bucket_name.
terraform init
terraform plan
terraform apply
```

The bootstrap state begins in local storage so it can create the remote bucket used by the environments. Keep that state file safe. The bucket has versioning, server-side encryption, and public access blocking enabled.

## 2. Configure and deploy an environment

The backend bucket may be in one region; the application stacks deploy to the two regions in that environment's `terraform.tfvars`. Initialize development with a state key separate from production:

```sh
cd ../envs/dev
cp terraform.tfvars.example terraform.tfvars
terraform init \
  -backend-config="bucket=YOUR_UNIQUE_STATE_BUCKET" \
  -backend-config="key=terraform-advanced/dev/terraform.tfstate" \
  -backend-config="region=us-east-1" \
  -backend-config="encrypt=true" \
  -backend-config="use_lockfile=true"
terraform fmt -check
terraform validate
terraform plan
terraform apply
terraform output primary_application_url
terraform output secondary_application_url
```

Use the same steps in `envs/prod` with key `terraform-advanced/prod/terraform.tfstate`. Configure the primary and secondary region, two valid Availability Zones per region, and non-overlapping VPC CIDRs in the environment variable file. AWS credentials need permissions in both application regions.

To enable Route 53 failover, set both `hosted_zone_id` and `domain_name` in the environment's `terraform.tfvars`. The hosted zone must already exist and be authoritative for that name. DNS health checks use HTTP on port 80. If either value is omitted, no Route 53 resources are created.

## Cost and cleanup

Each environment creates two NAT Gateways, two load balancers, and EC2 instances in both regions; these resources incur charges even when the application receives no traffic. Review the plan before applying and destroy the environment when finished:

```sh
cd envs/dev
terraform destroy
```

Destroy environments before removing the state bucket. To remove the bucket, first delete its state objects and versions, then run `terraform destroy` from `bootstrap-state`. Never destroy a state bucket while it contains state needed by an environment.

## CI

GitHub Actions runs `terraform fmt -check`, initializes without a backend, and validates the bootstrap, development, and production roots. It does not authenticate to AWS or apply infrastructure.
