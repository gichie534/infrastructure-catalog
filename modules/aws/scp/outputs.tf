output "id" {
  description = "ID of the Service Control Policy (`p-...`)."
  value       = aws_organizations_policy.this.id
}

output "arn" {
  description = "ARN of the Service Control Policy."
  value       = aws_organizations_policy.this.arn
}

output "name" {
  description = "Name of the Service Control Policy."
  value       = aws_organizations_policy.this.name
}

output "target_ids" {
  description = "Set of root, OU, and account IDs the Service Control Policy is attached to."
  value       = toset([for a in aws_organizations_policy_attachment.this : a.target_id])
}
