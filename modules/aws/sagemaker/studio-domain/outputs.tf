output "domain_id" {
  description = "Unique identifier of the SageMaker Studio Domain."
  value       = aws_sagemaker_domain.this.id
}

output "domain_arn" {
  description = "ARN of the SageMaker Studio Domain."
  value       = aws_sagemaker_domain.this.arn
}

output "domain_url" {
  description = "Web URL of the SageMaker Studio Domain."
  value       = aws_sagemaker_domain.this.url
}

output "home_efs_file_system_id" {
  description = "ID of the managed EFS file system created for the Studio Domain."
  value       = aws_sagemaker_domain.this.home_efs_file_system_id
}

output "execution_role_arn" {
  description = "ARN of the SageMaker Studio IAM execution role."
  value       = aws_iam_role.studio.arn
}

output "user_profile_names" {
  description = "Sorted list of Studio user profile names created in this domain."
  value       = sort(keys(aws_sagemaker_user_profile.this))
}
