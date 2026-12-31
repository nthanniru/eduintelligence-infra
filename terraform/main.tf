module "networking" {
  source = "./modules/networking"

  name_prefix                         = local.name_prefix
  vpc_cidr                            = var.vpc_cidr
  availability_zones                  = var.availability_zones
  public_subnet_cidrs                 = var.public_subnet_cidrs
  public_subnet_auto_assign_public_ip = var.public_subnet_auto_assign_public_ip
  private_app_subnet_cidrs            = var.private_app_subnet_cidrs
  private_db_subnet_cidrs             = var.private_db_subnet_cidrs
  nat_gateway_enabled                 = var.nat_gateway_enabled
  nat_gateway_count                   = var.nat_gateway_count
  common_tags                         = local.common_tags
}
