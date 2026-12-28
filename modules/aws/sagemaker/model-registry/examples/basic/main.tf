provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique name for the Model Package Group."
  type        = string
  default     = "example-sentiment-models"
}

resource "aws_s3_bucket" "artifacts" {
  bucket        = var.name
  force_destroy = true
}

module "sagemaker_model_registry" {
  source = "../../"

  name                        = var.name
  description                 = "Example SageMaker Model Package Group."
  s3_bucket_arns              = [aws_s3_bucket.artifacts.arn]
  enable_feature_store_access = true

  tags = {
    Environment = "example"
  }
}

output "model_package_group_name" {
  value = module.sagemaker_model_registry.model_package_group_name
}

output "execution_role_arn" {
  value = module.sagemaker_model_registry.execution_role_arn
}
