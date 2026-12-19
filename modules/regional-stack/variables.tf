variable "name" {
  description = "Name prefix applied to resources in this region."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for this regional VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones in this region."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "One public subnet CIDR for each Availability Zone."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "One private subnet CIDR for each Availability Zone."
  type        = list(string)
}

variable "instance_type" {
  description = "EC2 instance type used by the application fleet."
  type        = string
}

variable "min_size" {
  description = "Minimum number of application instances."
  type        = number
}

variable "desired_capacity" {
  description = "Initial desired number of application instances."
  type        = number
}

variable "max_size" {
  description = "Maximum number of application instances."
  type        = number
}

variable "app_message" {
  description = "Heading displayed by the sample web application."
  type        = string
}

variable "tags" {
  description = "Tags applied to resources in this region."
  type        = map(string)
  default     = {}
}
