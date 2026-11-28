output "name" {
  description = "Resource name of the floor setting (`<parent>/locations/global/floorSetting`)."
  value       = google_model_armor_floorsetting.this.name
}

output "integrated_services" {
  description = "Services the floor setting is enforced on (project scope only)."
  value       = local.integrated_services
}

output "enforced" {
  description = "Whether enforcement is on."
  value       = var.enforce
}
