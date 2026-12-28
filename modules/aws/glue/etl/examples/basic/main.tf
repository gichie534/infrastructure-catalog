provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the Glue database and bucket."
  type        = string
  default     = "example_glue_etl"
}

resource "aws_s3_bucket" "example" {
  bucket        = replace(var.name, "_", "-")
  force_destroy = true
}

module "glue_etl" {
  source = "../../"

  database_name        = replace(var.name, "-", "_")
  database_description = "Example Glue analytics database."
  s3_bucket_arns       = [aws_s3_bucket.example.arn]

  tables = {
    processed_feedback = {
      location = "s3://${aws_s3_bucket.example.bucket}/processed/"
      columns = [
        { name = "customer_id", type = "string" },
        { name = "feedback", type = "string" },
        { name = "sentiment", type = "string" },
      ]
    }
  }

  job = {
    name            = "${replace(var.name, "_", "-")}-job"
    script_location = "s3://${aws_s3_bucket.example.bucket}/scripts/etl.py"
    command_name    = "pythonshell"
    max_capacity    = 0.0625
  }

  tags = {
    Environment = "example"
  }
}

output "database_name" {
  value = module.glue_etl.database_name
}

output "job_name" {
  value = module.glue_etl.job_name
}
