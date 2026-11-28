output "id" {
  description = "Terraform ID of the deny policy (`<url-encoded attachment point>/<name>`)."
  value       = google_iam_deny_policy.this.id
}

output "name" {
  description = "Policy ID."
  value       = google_iam_deny_policy.this.name
}

output "attachment_point" {
  description = "Resource the policy is attached to."
  value       = var.attachment_point
}

output "rule_count" {
  description = "Number of deny rules."
  value       = length(var.rules)
}
