locals {
  public_subnets = {
    for index, az in var.availability_zones : az => var.public_subnet_cidrs[index]
  }
  private_app_subnets = {
    for index, az in var.availability_zones : az => var.private_app_subnet_cidrs[index]
  }
  private_db_subnets = {
    for index, az in var.availability_zones : az => var.private_db_subnet_cidrs[index]
  }
  subnet_cidrs = concat(
    var.public_subnet_cidrs,
    var.private_app_subnet_cidrs,
    var.private_db_subnet_cidrs,
  )
  subnet_prefix_lengths = [for cidr in local.subnet_cidrs : tonumber(split("/", cidr)[1])]
  subnet_network_starts = [
    for cidr in local.subnet_cidrs : sum([
      for index, octet in split(".", cidrhost(cidr, 0)) : tonumber(octet) * pow(256, 3 - index)
    ])
  ]
  subnet_network_ends = [
    for index, _ in local.subnet_cidrs : local.subnet_network_starts[index] + pow(2, 32 - local.subnet_prefix_lengths[index]) - 1
  ]
  vpc_network_start = sum([
    for index, octet in split(".", cidrhost(var.vpc_cidr, 0)) : tonumber(octet) * pow(256, 3 - index)
  ])
  vpc_prefix_length = tonumber(split("/", var.vpc_cidr)[1])
  vpc_network_end   = local.vpc_network_start + pow(2, 32 - local.vpc_prefix_length) - 1
  subnet_ranges_within_vpc = alltrue([
    for index, _ in local.subnet_cidrs : local.subnet_network_starts[index] >= local.vpc_network_start && local.subnet_network_ends[index] <= local.vpc_network_end
  ])
  subnet_ranges_do_not_overlap = alltrue(flatten([
    for index, _ in local.subnet_cidrs : [
      for other_index, _ in local.subnet_cidrs : index == other_index || local.subnet_network_ends[index] < local.subnet_network_starts[other_index] || local.subnet_network_ends[other_index] < local.subnet_network_starts[index]
    ]
  ]))
  subnet_prefixes_are_aws_valid = alltrue([
    for prefix_length in local.subnet_prefix_lengths : prefix_length >= 16 && prefix_length <= 28
  ])
  nat_availability_zones = slice(var.availability_zones, 0, var.nat_gateway_count)
  nat_subnet_by_app_az = {
    for index, az in var.availability_zones : az => var.nat_gateway_enabled ? local.nat_availability_zones[min(index, var.nat_gateway_count - 1)] : ""
  }

  common_tags = merge(var.common_tags, {
    Name = var.name_prefix
  })
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = local.common_tags

  lifecycle {
    precondition {
      condition     = local.subnet_ranges_within_vpc
      error_message = "Every public, private application, and private database subnet CIDR must be contained in vpc_cidr."
    }

    precondition {
      condition     = local.subnet_ranges_do_not_overlap
      error_message = "Public, private application, and private database subnet CIDRs must not overlap."
    }

    precondition {
      condition     = local.subnet_prefixes_are_aws_valid
      error_message = "AWS subnet CIDR prefixes must be between /16 and /28."
    }
  }
}

resource "aws_internet_gateway" "this" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-igw"
  })
}

resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = var.public_subnet_auto_assign_public_ip

  tags = merge(local.common_tags, {
    Name                     = "${var.name_prefix}-public-${each.key}"
    Tier                     = "public"
    "kubernetes.io/role/elb" = "1"
  })
}

resource "aws_subnet" "private_app" {
  for_each = local.private_app_subnets

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name                              = "${var.name_prefix}-app-${each.key}"
    Tier                              = "private-app"
    "kubernetes.io/role/internal-elb" = "1"
  })
}

resource "aws_subnet" "private_db" {
  for_each = local.private_db_subnets

  vpc_id                  = aws_vpc.this.id
  availability_zone       = each.key
  cidr_block              = each.value
  map_public_ip_on_launch = false

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-db-${each.key}"
    Tier = "private-db"
  })
}

resource "aws_eip" "nat" {
  for_each = toset(local.nat_availability_zones)

  domain = "vpc"

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-nat-eip-${each.key}"
  })
}

resource "aws_nat_gateway" "this" {
  for_each = toset(local.nat_availability_zones)

  allocation_id = aws_eip.nat[each.key].id
  subnet_id     = aws_subnet.public[each.key].id

  depends_on = [aws_internet_gateway.this]

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-nat-${each.key}"
  })
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-public"
    Tier = "public"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.this.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private_app" {
  for_each = local.private_app_subnets

  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-app-${each.key}"
    Tier = "private-app"
  })
}

resource "aws_route" "private_app_nat" {
  for_each = var.nat_gateway_enabled ? local.private_app_subnets : {}

  route_table_id         = aws_route_table.private_app[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.this[local.nat_subnet_by_app_az[each.key]].id
}

resource "aws_route_table_association" "private_app" {
  for_each = local.private_app_subnets

  subnet_id      = aws_subnet.private_app[each.key].id
  route_table_id = aws_route_table.private_app[each.key].id
}

resource "aws_route_table" "private_db" {
  for_each = local.private_db_subnets

  vpc_id = aws_vpc.this.id

  tags = merge(local.common_tags, {
    Name = "${var.name_prefix}-db-${each.key}"
    Tier = "private-db"
  })
}

resource "aws_route_table_association" "private_db" {
  for_each = local.private_db_subnets

  subnet_id      = aws_subnet.private_db[each.key].id
  route_table_id = aws_route_table.private_db[each.key].id
}

