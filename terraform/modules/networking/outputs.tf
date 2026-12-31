output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "public_subnet_auto_assign_public_ip" {
  description = "Whether public subnets automatically assign public IPv4 addresses."
  value       = var.public_subnet_auto_assign_public_ip
}

output "public_subnet_ids" {
  description = "Public subnet IDs in availability_zones order."
  value       = [for az in var.availability_zones : aws_subnet.public[az].id]
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs in availability_zones order."
  value       = [for az in var.availability_zones : aws_subnet.private_app[az].id]
}

output "private_db_subnet_ids" {
  description = "Isolated private database subnet IDs in availability_zones order."
  value       = [for az in var.availability_zones : aws_subnet.private_db[az].id]
}

output "public_route_table_id" {
  description = "Route table ID associated with public subnets."
  value       = aws_route_table.public.id
}

output "private_app_route_table_ids" {
  description = "Private application route table IDs in availability_zones order."
  value       = [for az in var.availability_zones : aws_route_table.private_app[az].id]
}

output "private_db_route_table_ids" {
  description = "Isolated private database route table IDs in availability_zones order."
  value       = [for az in var.availability_zones : aws_route_table.private_db[az].id]
}

output "nat_gateway_ids" {
  description = "NAT gateway IDs in the first nat_gateway_count availability zones; empty when disabled."
  value       = [for az in local.nat_availability_zones : aws_nat_gateway.this[az].id]
}
