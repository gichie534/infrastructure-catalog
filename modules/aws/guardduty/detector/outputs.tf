output "detector_id" {
  description = "ID of the regional GuardDuty detector."
  value       = aws_guardduty_detector.this.id
}

output "arn" {
  description = "ARN of the regional GuardDuty detector."
  value       = aws_guardduty_detector.this.arn
}

output "account_id" {
  description = "AWS account ID owning the detector."
  value       = aws_guardduty_detector.this.account_id
}
