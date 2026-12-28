provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the example workgroup and result bucket."
  type        = string
  default     = "example-athena-wg"
}

resource "aws_s3_bucket" "results" {
  bucket        = var.name
  force_destroy = true
}

module "athena_workgroup" {
  source = "../../"

  name            = var.name
  description     = "Example Athena workgroup with 1 GiB scan cap."
  output_location = "s3://${aws_s3_bucket.results.bucket}/athena-results/"
  force_destroy   = true

  tags = {
    Environment = "example"
  }
}

output "workgroup_name" {
  value = module.athena_workgroup.name
}

output "workgroup_arn" {
  value = module.athena_workgroup.arn
}
