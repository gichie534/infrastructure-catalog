output "name" {
  description = "Name of the SageMaker Feature Group."
  value       = aws_sagemaker_feature_group.this.feature_group_name
}

output "arn" {
  description = "ARN of the SageMaker Feature Group."
  value       = aws_sagemaker_feature_group.this.arn
}

output "offline_store_s3_uri" {
  description = "Configured S3 URI for the offline store, or null if disabled."
  value       = var.offline_store_s3_uri
}
