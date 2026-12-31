output "environment" {
  description = "Environment selected for this Terraform configuration."
  value       = var.environment
}

output "aws_region" {
  description = "AWS region selected for this Terraform configuration."
  value       = var.aws_region
}

output "vpc_cidr" {
  description = "IPv4 CIDR block selected for the environment VPC."
  value       = var.vpc_cidr
}

output "public_subnet_auto_assign_public_ip" {
  description = "Whether public subnets automatically assign public IPv4 addresses."
  value       = module.networking.public_subnet_auto_assign_public_ip
}

output "name_prefix" {
  description = "Standard name prefix for environment resources."
  value       = local.name_prefix
}

output "vpc_id" {
  description = "ID of the environment VPC."
  value       = module.networking.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs, ordered by configured availability zones."
  value       = module.networking.public_subnet_ids
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs, ordered by configured availability zones."
  value       = module.networking.private_app_subnet_ids
}

output "private_db_subnet_ids" {
  description = "Isolated private database subnet IDs, ordered by configured availability zones."
  value       = module.networking.private_db_subnet_ids
}

output "public_route_table_id" {
  description = "Route table ID associated with public subnets."
  value       = module.networking.public_route_table_id
}

output "private_app_route_table_ids" {
  description = "Private application route table IDs."
  value       = module.networking.private_app_route_table_ids
}

output "private_db_route_table_ids" {
  description = "Isolated private database route table IDs."
  value       = module.networking.private_db_route_table_ids
}

output "nat_gateway_ids" {
  description = "NAT gateway IDs, or an empty list when NAT is disabled."
  value       = module.networking.nat_gateway_ids
}
