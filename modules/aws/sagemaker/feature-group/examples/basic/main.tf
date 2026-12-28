provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the example Feature Group and offline bucket."
  type        = string
  default     = "example-feature-group"
}

resource "aws_s3_bucket" "offline" {
  bucket        = var.name
  force_destroy = true
}

data "aws_iam_policy_document" "sm_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "example" {
  name               = "${var.name}-role"
  assume_role_policy = data.aws_iam_policy_document.sm_assume.json
}

data "aws_iam_policy_document" "offline_s3" {
  statement {
    actions   = ["s3:PutObject", "s3:GetObject", "s3:ListBucket", "s3:GetBucketAcl"]
    resources = [aws_s3_bucket.offline.arn, "${aws_s3_bucket.offline.arn}/*"]
  }
}

resource "aws_iam_role_policy" "offline_s3" {
  name   = "offline-s3"
  role   = aws_iam_role.example.id
  policy = data.aws_iam_policy_document.offline_s3.json
}

module "feature_group" {
  source = "../../"

  name                           = var.name
  description                    = "Example SageMaker Feature Group."
  role_arn                       = aws_iam_role.example.arn
  record_identifier_feature_name = "feedback_id"
  event_time_feature_name        = "event_time"
  offline_store_s3_uri           = "s3://${aws_s3_bucket.offline.bucket}/feature-store/"
  disable_glue_table_creation    = true
  enable_online_store            = false

  features = [
    { name = "feedback_id", type = "String" },
    { name = "event_time", type = "String" },
    { name = "score", type = "Fractional" },
  ]

  tags = {
    Environment = "example"
  }

  depends_on = [aws_iam_role_policy.offline_s3]
}

output "feature_group_name" {
  value = module.feature_group.name
}

output "feature_group_arn" {
  value = module.feature_group.arn
}
