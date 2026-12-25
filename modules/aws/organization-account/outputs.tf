output "id" {
  description = "12-digit AWS account ID of the created member account."
  value       = aws_organizations_account.this.id
}

output "arn" {
  description = "ARN of the member account."
  value       = aws_organizations_account.this.arn
}

output "name" {
  description = "Display name of the member account."
  value       = aws_organizations_account.this.name
}

output "email" {
  description = "Root email address of the member account."
  value       = aws_organizations_account.this.email
}

output "management_access_role_arn" {
  description = "ARN of the management-trusted IAM role AWS Organizations bootstrapped in the member account (`arn:aws:iam::<id>:role/<role_name>`)."
  value       = "arn:aws:iam::${aws_organizations_account.this.id}:role/${var.role_name}"
}
