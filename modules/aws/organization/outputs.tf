output "id" {
  description = "ID of the AWS Organization (for example `o-exampleorgid`). Used in `aws:PrincipalOrgID` IAM conditions."
  value       = aws_organizations_organization.this.id
}

output "arn" {
  description = "ARN of the AWS Organization."
  value       = aws_organizations_organization.this.arn
}

output "root_id" {
  description = "ID of the organization root (`r-...`). Pass this as `parent_id` to top-level `aws/organizational-unit` instances."
  value       = aws_organizations_organization.this.roots[0].id
}

output "root_arn" {
  description = "ARN of the organization root."
  value       = aws_organizations_organization.this.roots[0].arn
}

output "master_account_id" {
  description = "12-digit AWS account ID of the organization's management (payer) account."
  value       = aws_organizations_organization.this.master_account_id
}

output "master_account_email" {
  description = "Email address associated with the organization's management account."
  value       = aws_organizations_organization.this.master_account_email
}
