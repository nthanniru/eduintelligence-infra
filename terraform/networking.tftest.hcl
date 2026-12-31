mock_provider "aws" {}

run "staging_network_settings" {
  command = plan

  variables {
    environment              = "stg"
    vpc_cidr                 = "10.20.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.20.0.0/24", "10.20.1.0/24"]
    private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
    private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
    nat_gateway_enabled      = true
    nat_gateway_count        = 1
  }

  assert {
    condition     = output.vpc_cidr == "10.20.0.0/16" && output.environment == "stg"
    error_message = "Staging must use its configured VPC CIDR and environment name."
  }

  assert {
    condition     = length(output.public_subnet_ids) == 2 && length(output.private_app_subnet_ids) == 2 && length(output.private_db_subnet_ids) == 2
    error_message = "Staging must create each subnet tier in both availability zones."
  }

  assert {
    condition     = length(output.nat_gateway_ids) == 1
    error_message = "Staging must create one NAT gateway."
  }

  assert {
    condition     = output.public_subnet_auto_assign_public_ip == false
    error_message = "Public subnet automatic public IP assignment must default to disabled."
  }
}

run "production_network_settings" {
  command = plan

  variables {
    environment              = "prod"
    vpc_cidr                 = "10.30.0.0/16"
    availability_zones       = ["ap-south-1a", "ap-south-1b"]
    public_subnet_cidrs      = ["10.30.0.0/24", "10.30.1.0/24"]
    private_app_subnet_cidrs = ["10.30.16.0/20", "10.30.32.0/20"]
    private_db_subnet_cidrs  = ["10.30.2.0/24", "10.30.3.0/24"]
    nat_gateway_enabled      = true
    nat_gateway_count        = 2
  }

  assert {
    condition     = output.vpc_cidr == "10.30.0.0/16" && output.environment == "prod"
    error_message = "Production must use its configured VPC CIDR and environment name."
  }

  assert {
    condition     = length(output.public_subnet_ids) == 2 && length(output.private_app_subnet_ids) == 2 && length(output.private_db_subnet_ids) == 2
    error_message = "Production must create each subnet tier in both availability zones."
  }

  assert {
    condition     = length(output.nat_gateway_ids) == 2
    error_message = "Production must create one NAT gateway in each configured availability zone."
  }
}
