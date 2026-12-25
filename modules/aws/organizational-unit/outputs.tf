output "id" {
  description = "ID of the Organizational Unit (`ou-...`). Pass as `parent_id` to child OUs or member accounts, or in `target_ids` on `aws/scp`."
  value       = aws_organizations_organizational_unit.this.id
}

output "arn" {
  description = "ARN of the Organizational Unit."
  value       = aws_organizations_organizational_unit.this.arn
}

output "name" {
  description = "Name of the Organizational Unit."
  value       = aws_organizations_organizational_unit.this.name
}
