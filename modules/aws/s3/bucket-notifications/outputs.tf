output "id" {
  description = "ID of the S3 bucket notification configuration (equal to the bucket name)."
  value       = aws_s3_bucket_notification.this.id
}

output "bucket_id" {
  description = "Name of the S3 bucket configured with notifications."
  value       = aws_s3_bucket_notification.this.bucket
}
