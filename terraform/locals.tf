locals {
  name_prefix = "eduintelligence-${var.environment}"

  common_tags = {
    Project     = "EduIntelligence"
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
