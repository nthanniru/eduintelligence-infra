mock_provider "aws" {}

run "valid_remote_state_bucket_configuration" {
  command = plan

  variables {
    project_name = "eduintelligence"
    aws_region   = "ap-south-1"
    bucket_name  = "edu-state-bootstrap-example"
    tags = {
      Owner       = "DevOps"
      Environment = "shared"
      CostCenter  = "platform"
    }
  }

  assert {
    condition     = aws_s3_bucket.state.bucket == "edu-state-bootstrap-example"
    error_message = "The bootstrap must use the configured S3 bucket name."
  }

  assert {
    condition     = aws_s3_bucket_versioning.state.versioning_configuration[0].status == "Enabled"
    error_message = "S3 bucket versioning must be enabled."
  }

  assert {
    condition = anytrue([
      for rule in aws_s3_bucket_server_side_encryption_configuration.state.rule :
      rule.apply_server_side_encryption_by_default[0].sse_algorithm == "AES256"
    ])
    error_message = "S3 bucket encryption must use AES256."
  }

  assert {
    condition = (
      aws_s3_bucket_public_access_block.state.block_public_acls &&
      aws_s3_bucket_public_access_block.state.block_public_policy &&
      aws_s3_bucket_public_access_block.state.ignore_public_acls &&
      aws_s3_bucket_public_access_block.state.restrict_public_buckets
    )
    error_message = "All S3 public access block settings must be enabled."
  }

  assert {
    condition = (
      data.aws_iam_policy_document.state_bucket.statement[0].effect == "Deny" &&
      one(data.aws_iam_policy_document.state_bucket.statement[0].condition).variable == "aws:SecureTransport" &&
      one(data.aws_iam_policy_document.state_bucket.statement[0].condition).values[0] == "false"
    )
    error_message = "The bucket policy must deny requests that do not use HTTPS."
  }

  assert {
    condition     = output.state_bucket_name == "edu-state-bootstrap-example" && output.aws_region == "ap-south-1"
    error_message = "Bootstrap outputs must expose the configured bucket name and region."
  }
}

run "rejects_uppercase_bucket_name" {
  command = plan

  variables {
    bucket_name = "EduStateBucket"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_bucket_name_that_is_too_short" {
  command = plan

  variables {
    bucket_name = "ab"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_bucket_name_that_is_too_long" {
  command = plan

  variables {
    bucket_name = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_consecutive_periods" {
  command = plan

  variables {
    bucket_name = "edu..state-bucket"
  }

  expect_failures = [var.bucket_name]
}

run "rejects_ipv4_address_bucket_name" {
  command = plan

  variables {
    bucket_name = "192.168.10.20"
  }

  expect_failures = [var.bucket_name]
}
