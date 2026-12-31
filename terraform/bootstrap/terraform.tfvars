project_name = "eduintelligence"
aws_region   = "ap-south-1"

# Replace <AWS_ACCOUNT_ID> with the intended account ID before any real plan.
bucket_name = "eduintelligence-terraform-state-<AWS_ACCOUNT_ID>"

tags = {
  Owner       = "DevOps"
  Environment = "shared"
  CostCenter  = "platform"
}
