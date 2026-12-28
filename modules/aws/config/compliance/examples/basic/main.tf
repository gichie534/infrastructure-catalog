provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example (must not already have an AWS Config recorder)."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the example Config recorder and delivery bucket."
  type        = string
  default     = "example-config-compliance"
}

resource "aws_s3_bucket" "config" {
  bucket        = var.name
  force_destroy = true
}

module "config_compliance" {
  source = "../../"

  name                 = var.name
  delivery_bucket_name = aws_s3_bucket.config.bucket
  delivery_bucket_arn  = aws_s3_bucket.config.arn

  managed_rules = {
    "${var.name}-s3-sse" = {
      description       = "Checks that S3 buckets have server-side encryption enabled."
      source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
      resource_types    = ["AWS::S3::Bucket"]
    }
  }

  tags = {
    Environment = "example"
  }
}

output "recorder_id" {
  value = module.config_compliance.recorder_id
}

output "rule_arns" {
  value = module.config_compliance.rule_arns
}
