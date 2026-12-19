variable "project_name" {
  description = "Short project identifier used in resource names."
  type        = string
  default     = "tf-advanced"
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
  default     = "prod"
}

variable "regions" {
  description = "Primary and secondary regional network configuration."
  type = object({
    primary = object({
      region               = string
      availability_zones   = list(string)
      vpc_cidr             = string
      public_subnet_cidrs  = list(string)
      private_subnet_cidrs = list(string)
    })
    secondary = object({
      region               = string
      availability_zones   = list(string)
      vpc_cidr             = string
      public_subnet_cidrs  = list(string)
      private_subnet_cidrs = list(string)
    })
  })
  default = {
    primary = {
      region               = "us-east-1"
      availability_zones   = ["us-east-1a", "us-east-1b"]
      vpc_cidr             = "10.20.0.0/16"
      public_subnet_cidrs  = ["10.20.1.0/24", "10.20.2.0/24"]
      private_subnet_cidrs = ["10.20.11.0/24", "10.20.12.0/24"]
    }
    secondary = {
      region               = "us-west-2"
      availability_zones   = ["us-west-2a", "us-west-2b"]
      vpc_cidr             = "10.40.0.0/16"
      public_subnet_cidrs  = ["10.40.1.0/24", "10.40.2.0/24"]
      private_subnet_cidrs = ["10.40.11.0/24", "10.40.12.0/24"]
    }
  }

  validation {
    condition     = var.regions.primary.region != var.regions.secondary.region
    error_message = "The primary and secondary regions must be different."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the web application in each region."
  type        = string
  default     = "t3.small"
}

variable "min_size" {
  description = "Minimum number of application instances per region."
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Initial desired number of application instances per region."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of application instances per region."
  type        = number
  default     = 4
}

variable "app_message" {
  description = "Heading displayed on the sample web page."
  type        = string
  default     = "Hello from Terraform Advanced - Production"
}

variable "hosted_zone_id" {
  description = "Optional Route 53 hosted zone ID for DNS failover."
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "Optional DNS record name, such as app.example.com."
  type        = string
  default     = ""

  validation {
    condition     = (var.hosted_zone_id == "") == (var.domain_name == "")
    error_message = "Set both hosted_zone_id and domain_name to enable DNS failover, or leave both empty."
  }
}
