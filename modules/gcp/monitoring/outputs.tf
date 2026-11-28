output "dashboard_ids" {
  description = "Dashboard resource IDs by label."
  value       = { for k, d in google_monitoring_dashboard.this : k => d.id }
}

output "alert_policy_ids" {
  description = "Alert policy resource names by label (threshold and log-match combined)."
  value = merge(
    { for k, p in google_monitoring_alert_policy.threshold : k => p.name },
    { for k, p in google_monitoring_alert_policy.log_match : k => p.name },
  )
}
