provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Base name for the example Kinesis stream and Lambda function."
  type        = string
  default     = "example-esm"
}

data "archive_file" "placeholder" {
  type        = "zip"
  output_path = "${path.module}/placeholder.zip"

  source {
    content  = "def handler(event, context): return {'ok': True}"
    filename = "index.py"
  }
}

resource "aws_kinesis_stream" "example" {
  name                      = var.name
  shard_count               = 1
  enforce_consumer_deletion = true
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

data "aws_iam_policy_document" "kinesis_read" {
  statement {
    actions = [
      "kinesis:GetRecords",
      "kinesis:GetShardIterator",
      "kinesis:DescribeStream",
      "kinesis:DescribeStreamSummary",
      "kinesis:ListShards",
    ]
    resources = [aws_kinesis_stream.example.arn]
  }
}

resource "aws_iam_role_policy" "kinesis_read" {
  name   = "kinesis-read"
  role   = aws_iam_role.example.id
  policy = data.aws_iam_policy_document.kinesis_read.json
}

resource "aws_lambda_function" "example" {
  function_name    = var.name
  role             = aws_iam_role.example.arn
  filename         = data.archive_file.placeholder.output_path
  source_code_hash = data.archive_file.placeholder.output_base64sha256
  handler          = "index.handler"
  runtime          = "python3.12"

  depends_on = [aws_iam_role_policy.kinesis_read]
}

module "event_source_mapping" {
  source = "../../"

  function_name                  = aws_lambda_function.example.function_name
  event_source_arn               = aws_kinesis_stream.example.arn
  starting_position              = "LATEST"
  batch_size                     = 10
  bisect_batch_on_function_error = true
  maximum_retry_attempts         = 2

  tags = {
    Environment = "example"
  }
}

output "mapping_id" {
  value = module.event_source_mapping.id
}

output "mapping_arn" {
  value = module.event_source_mapping.arn
}
