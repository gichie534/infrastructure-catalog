output "model_package_group_name" {
  description = "Name of the SageMaker Model Package Group."
  value       = aws_sagemaker_model_package_group.this.model_package_group_name
}

output "model_package_group_arn" {
  description = "ARN of the SageMaker Model Package Group."
  value       = aws_sagemaker_model_package_group.this.arn
}

output "execution_role_arn" {
  description = "ARN of the SageMaker execution IAM role."
  value       = aws_iam_role.execution.arn
}

output "execution_role_name" {
  description = "Name of the SageMaker execution IAM role."
  value       = aws_iam_role.execution.name
}
