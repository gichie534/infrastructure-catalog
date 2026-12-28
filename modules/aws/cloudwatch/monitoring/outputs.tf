output "dashboard_arns" {
  description = "Map of CloudWatch dashboard ARNs keyed by dashboard name."
  value       = { for k, d in aws_cloudwatch_dashboard.this : k => d.dashboard_arn }
}

output "metric_alarm_arns" {
  description = "Map of metric alarm ARNs keyed by alarm name."
  value       = { for k, a in aws_cloudwatch_metric_alarm.metric : k => a.arn }
}

output "log_metric_alarm_arns" {
  description = "Map of log-match alarm ARNs keyed by alarm name."
  value       = { for k, a in aws_cloudwatch_metric_alarm.log_match : k => a.arn }
}
