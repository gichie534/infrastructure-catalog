output "name" {
  description = "Service name (what `gcloud run deploy <name>` takes)."
  value       = google_cloud_run_v2_service.this.name
}

output "id" {
  description = "Full resource ID of the service."
  value       = google_cloud_run_v2_service.this.id
}

output "uri" {
  description = "HTTPS URL of the service. Also the audience for identity tokens that invoke it."
  value       = google_cloud_run_v2_service.this.uri
}

output "location" {
  description = "Region of the service."
  value       = google_cloud_run_v2_service.this.location
}

output "service_account_email" {
  description = "Runtime service account."
  value       = var.service_account_email
}

output "invoker_members" {
  description = "Members granted roles/run.invoker."
  value       = sort([for m in google_cloud_run_v2_service_iam_member.invoker : m.member])
}
