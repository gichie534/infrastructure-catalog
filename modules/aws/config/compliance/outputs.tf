output "recorder_id" {
  description = "Name (ID) of the AWS Config configuration recorder."
  value       = aws_config_configuration_recorder.this.id
}

output "role_arn" {
  description = "ARN of the AWS Config IAM service role."
  value       = aws_iam_role.config.arn
}

output "rule_arns" {
  description = "Map of AWS Managed Config Rule ARNs keyed by rule name."
  value       = { for k, r in aws_config_config_rule.managed : k => r.arn }
}
