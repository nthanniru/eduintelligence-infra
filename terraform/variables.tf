variable "environment" {
  description = "Deployment environment. Use stg or prod."
  type        = string

  validation {
    condition     = contains(["stg", "prod"], var.environment)
    error_message = "environment must be either stg or prod."
  }
}

variable "aws_region" {
  description = "AWS region for resources created by this configuration."
  type        = string
  default     = "ap-south-1"
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the environment VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability zones used for public, application, and database subnets."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs in availability_zones order."
  type        = list(string)
}

variable "public_subnet_auto_assign_public_ip" {
  description = "Whether public subnets automatically assign public IPv4 addresses to launched instances."
  type        = bool
  default     = false
}

variable "private_app_subnet_cidrs" {
  description = "Private application subnet CIDRs in availability_zones order."
  type        = list(string)
}

variable "private_db_subnet_cidrs" {
  description = "Private database subnet CIDRs in availability_zones order."
  type        = list(string)
}

variable "nat_gateway_enabled" {
  description = "Whether private application subnets receive outbound internet routes through NAT gateways."
  type        = bool
}

variable "nat_gateway_count" {
  description = "Number of NAT gateways; use zero when disabled and no more than the number of availability zones when enabled."
  type        = number

  validation {
    condition     = var.nat_gateway_count == floor(var.nat_gateway_count) && ((var.nat_gateway_enabled && var.nat_gateway_count >= 1 && var.nat_gateway_count <= length(var.availability_zones)) || (!var.nat_gateway_enabled && var.nat_gateway_count == 0))
    error_message = "Set nat_gateway_count to 1..the number of availability zones when NAT is enabled, or zero when disabled."
  }
}
