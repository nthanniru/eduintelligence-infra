mock_provider "aws" {
  mock_resource "aws_route_table" {
    defaults = {
      route = []
    }
  }
}

run "subnet_tags_and_database_isolation" {
  command = apply

  variables {
    name_prefix              = "eduintelligence-stg"
    vpc_cidr                 = "10.20.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.20.0.0/24", "10.20.1.0/24"]
    private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
    private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
    nat_gateway_enabled      = true
    nat_gateway_count        = 1
    common_tags              = { Project = "EduIntelligence", Environment = "stg", ManagedBy = "Terraform" }
  }

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private_app) == 2 && length(aws_subnet.private_db) == 2
    error_message = "The module must create one subnet of each tier in every configured AZ."
  }

  assert {
    condition     = alltrue([for subnet in values(aws_subnet.public) : subnet.tags["kubernetes.io/role/elb"] == "1"])
    error_message = "Public subnets must have the Kubernetes external load balancer discovery tag."
  }

  assert {
    condition     = alltrue([for subnet in values(aws_subnet.private_app) : subnet.tags["kubernetes.io/role/internal-elb"] == "1"])
    error_message = "Private application subnets must have the Kubernetes internal load balancer discovery tag."
  }

  assert {
    condition     = alltrue([for subnet in values(aws_subnet.private_db) : !contains(keys(subnet.tags), "kubernetes.io/role/elb") && !contains(keys(subnet.tags), "kubernetes.io/role/internal-elb")])
    error_message = "Database subnets must not have Kubernetes load balancer discovery tags."
  }

  assert {
    condition     = alltrue([for subnet in values(aws_subnet.public) : subnet.map_public_ip_on_launch == false])
    error_message = "Public IP auto-assignment must be disabled by default."
  }

  assert {
    condition     = length(aws_route_table.private_db) == 2 && alltrue([for route_table in values(aws_route_table.private_db) : length(route_table.route) == 0])
    error_message = "Database route tables must contain no internet or NAT default routes."
  }
}

run "rejects_subnets_outside_vpc" {
  command = plan

  variables {
    name_prefix              = "eduintelligence-test"
    vpc_cidr                 = "10.20.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.21.0.0/24", "10.20.1.0/24"]
    private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
    private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
    nat_gateway_enabled      = false
    nat_gateway_count        = 0
  }

  expect_failures = [aws_vpc.this]
}

run "rejects_overlapping_subnets" {
  command = plan

  variables {
    name_prefix              = "eduintelligence-test"
    vpc_cidr                 = "10.20.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.20.0.0/24", "10.20.0.0/24"]
    private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
    private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
    nat_gateway_enabled      = false
    nat_gateway_count        = 0
  }

  expect_failures = [aws_vpc.this]
}

run "rejects_aws_invalid_subnet_prefix" {
  command = plan

  variables {
    name_prefix              = "eduintelligence-test"
    vpc_cidr                 = "10.20.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.20.0.0/29", "10.20.1.0/24"]
    private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
    private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
    nat_gateway_enabled      = false
    nat_gateway_count        = 0
  }

  expect_failures = [aws_vpc.this]
}
