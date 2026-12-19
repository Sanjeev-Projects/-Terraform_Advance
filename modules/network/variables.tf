variable "name" {
  description = "Name prefix applied to network resources."
  type        = string
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones in which to create subnets."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2 && length(distinct(var.availability_zones)) == length(var.availability_zones)
    error_message = "Provide at least two unique Availability Zones."
  }
}

variable "public_subnet_cidrs" {
  description = "One public subnet CIDR for each Availability Zone."
  type        = list(string)
}

variable "private_subnet_cidrs" {
  description = "One private subnet CIDR for each Availability Zone."
  type        = list(string)
}

variable "tags" {
  description = "Tags applied to network resources."
  type        = map(string)
  default     = {}
}
