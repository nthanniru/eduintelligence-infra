environment = "stg"
aws_region  = "ap-south-1"

vpc_cidr                 = "10.20.0.0/16"
availability_zones       = ["ap-south-1a", "ap-south-1b"]
public_subnet_cidrs      = ["10.20.0.0/24", "10.20.1.0/24"]
private_app_subnet_cidrs = ["10.20.16.0/20", "10.20.32.0/20"]
private_db_subnet_cidrs  = ["10.20.2.0/24", "10.20.3.0/24"]
nat_gateway_enabled      = true
nat_gateway_count        = 1
