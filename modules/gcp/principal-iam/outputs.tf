output "member" {
  description = "The member every grant went to."
  value       = var.member
}

output "project_roles" {
  description = "Project-level roles granted."
  value       = sort([for g in google_project_iam_member.this : g.role])
}

output "grants" {
  description = "Resource-scoped grants by kind, label => \"<resource> <role>\". Handy for asserting a principal's blast radius."
  value = {
    buckets          = { for k, g in google_storage_bucket_iam_member.this : k => "${g.bucket} ${g.role}" }
    datasets         = { for k, g in google_bigquery_dataset_iam_member.this : k => "${g.dataset_id} ${g.role}" }
    secrets          = { for k, g in google_secret_manager_secret_iam_member.this : k => "${g.secret_id} ${g.role}" }
    service_accounts = { for k, g in google_service_account_iam_member.this : k => "${g.service_account_id} ${g.role}" }
    topics           = { for k, g in google_pubsub_topic_iam_member.this : k => "${g.topic} ${g.role}" }
  }
}
