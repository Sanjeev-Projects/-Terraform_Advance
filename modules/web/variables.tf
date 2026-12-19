variable "name" {
  description = "Name prefix applied to application resources."
  type        = string
}

variable "vpc_id" {
  description = "ID of the VPC in which to deploy the application."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the load balancer."
  type        = map(string)
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for the Auto Scaling group."
  type        = map(string)
}

variable "instance_type" {
  description = "EC2 instance type used by the application fleet."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of application instances."
  type        = number
}

variable "desired_capacity" {
  description = "Initial desired number of application instances."
  type        = number

  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "desired_capacity must be between min_size and max_size."
  }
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
  description = "Tags applied to application resources."
  type        = map(string)
  default     = {}
}
