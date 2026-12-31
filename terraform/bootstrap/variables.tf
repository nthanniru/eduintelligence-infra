variable "project_name" {
  description = "Short lowercase project identifier used in common resource tags."
  type        = string
  default     = "eduintelligence"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project_name))
    error_message = "project_name must be 2 to 31 lowercase letters, numbers, or hyphens and start with a letter."
  }
}

variable "aws_region" {
  description = "AWS region where the Terraform state bucket will be created."
  type        = string
  default     = "ap-south-1"

  validation {
    condition     = trimspace(var.aws_region) != ""
    error_message = "aws_region must not be empty."
  }
}

variable "bucket_name" {
  description = "Globally unique S3 bucket name for encrypted Terraform state. Replace the account ID placeholder in terraform.tfvars before planning."
  type        = string

  validation {
    condition = (
      length(var.bucket_name) >= 3 &&
      length(var.bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.bucket_name)) &&
      !strcontains(var.bucket_name, "..") &&
      !can(cidrnetmask("${var.bucket_name}/32"))
    )
    error_message = "bucket_name must be 3-63 lowercase letters, numbers, periods, or hyphens; start and end with a letter or number; contain no consecutive periods; and not resemble an IPv4 address."
  }
}

variable "tags" {
  description = "Additional tags for the state bucket. Project, ManagedBy, and Component are set by this module."
  type        = map(string)
  default     = {}
}
