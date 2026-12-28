provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the example bucket and Lambda."
  type        = string
  default     = "example-s3-notif"
}

data "archive_file" "placeholder" {
  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = "def handler(event, context): return {'ok': True}"
    filename = "index.py"
  }
}

resource "aws_s3_bucket" "example" {
  bucket        = var.name
  force_destroy = true
}

data "aws_iam_policy_document" "lambda_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "example" {
  name               = "${var.name}-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

resource "aws_lambda_function" "example" {
  function_name    = var.name
  role             = aws_iam_role.example.arn
  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256
  handler          = "index.handler"
  runtime          = "python3.12"
}

module "bucket_notifications" {
  source = "../../"

  bucket_id  = aws_s3_bucket.example.id
  bucket_arn = aws_s3_bucket.example.arn

  lambda_notifications = {
    uploads = {
      function_name = aws_lambda_function.example.function_name
      function_arn  = aws_lambda_function.example.arn
      filter_prefix = "uploads/"
    }
  }
}

output "notification_id" {
  value = module.bucket_notifications.id
}
