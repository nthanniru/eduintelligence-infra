variable "name_prefix" {
  description = "Prefix applied to names of networking resources."
  type        = string

  validation {
    condition     = trimspace(var.name_prefix) != ""
    error_message = "name_prefix must not be empty."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR block for the VPC."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "availability_zones" {
  description = "Availability zones used by each subnet tier, in matching list order. At least two are required."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2 && length(distinct(var.availability_zones)) == length(var.availability_zones)
    error_message = "availability_zones must contain at least two unique zones."
  }
}

variable "public_subnet_cidrs" {
  description = "One public subnet CIDR per availability zone, in availability_zones order."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_cidrs) == length(var.availability_zones) && alltrue([for cidr in var.public_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "public_subnet_cidrs must contain one valid IPv4 CIDR for every availability zone."
  }
}

variable "public_subnet_auto_assign_public_ip" {
  description = "Whether public subnets automatically assign public IPv4 addresses to launched instances."
  type        = bool
  default     = false
}

variable "private_app_subnet_cidrs" {
  description = "One private application subnet CIDR per availability zone, in availability_zones order."
  type        = list(string)

  validation {
    condition     = length(var.private_app_subnet_cidrs) == length(var.availability_zones) && alltrue([for cidr in var.private_app_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "private_app_subnet_cidrs must contain one valid IPv4 CIDR for every availability zone."
  }
}

variable "private_db_subnet_cidrs" {
  description = "One isolated private database subnet CIDR per availability zone, in availability_zones order."
  type        = list(string)

  validation {
    condition     = length(var.private_db_subnet_cidrs) == length(var.availability_zones) && alltrue([for cidr in var.private_db_subnet_cidrs : can(cidrnetmask(cidr))])
    error_message = "private_db_subnet_cidrs must contain one valid IPv4 CIDR for every availability zone."
  }
}

variable "nat_gateway_enabled" {
  description = "Whether to create NAT gateways for private application subnet egress."
  type        = bool
}

variable "nat_gateway_count" {
  description = "Number of NAT gateways. Must be zero when disabled and between one and the availability zone count when enabled."
  type        = number

  validation {
    condition     = var.nat_gateway_count == floor(var.nat_gateway_count) && ((var.nat_gateway_enabled && var.nat_gateway_count >= 1 && var.nat_gateway_count <= length(var.availability_zones)) || (!var.nat_gateway_enabled && var.nat_gateway_count == 0))
    error_message = "Set nat_gateway_count to 1..the number of availability zones when NAT is enabled, or zero when disabled."
  }
}

variable "common_tags" {
  description = "Common tags applied to all supported networking resources."
  type        = map(string)
  default     = {}
}
