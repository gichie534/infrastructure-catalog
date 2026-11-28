output "instance_connection_name" {
  description = "Connection name (project:region:instance) of the created instance."
  value       = module.cloud_sql.instance_connection_name
}

output "psc_service_attachment_link" {
  description = "Service attachment a PSC endpoint would target."
  value       = module.cloud_sql.psc_service_attachment_link
}

output "dns_name" {
  description = "DNS name of the instance."
  value       = module.cloud_sql.dns_name
}

output "private_ip_address" {
  description = "Private IP on a VPC; empty for a PSC-only instance."
  value       = module.cloud_sql.private_ip_address
}

output "data_api_access" {
  description = "Data API setting of the instance."
  value       = module.cloud_sql.data_api_access
}
