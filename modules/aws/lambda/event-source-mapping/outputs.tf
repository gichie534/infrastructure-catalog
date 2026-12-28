output "id" {
  description = "UUID of the Lambda event source mapping."
  value       = aws_lambda_event_source_mapping.this.uuid
}

output "arn" {
  description = "ARN of the Lambda event source mapping."
  value       = aws_lambda_event_source_mapping.this.arn
}

output "state" {
  description = "Current state of the event source mapping (e.g. Enabled, Disabled)."
  value       = aws_lambda_event_source_mapping.this.state
}

output "function_arn" {
  description = "ARN of the target Lambda function."
  value       = aws_lambda_event_source_mapping.this.function_arn
}
