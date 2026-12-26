output "zone_id" {
  description = "Cloudflare Zone ID that received the managed DNS records."
  value       = local.zone_id
}

output "record_ids" {
  description = "Map of caller record key to Cloudflare DNS record ID."
  value       = { for k, r in cloudflare_dns_record.this : k => r.id }
}

output "record_names" {
  description = "Map of caller record key to normalized record name returned by Cloudflare."
  value       = { for k, r in cloudflare_dns_record.this : k => r.name }
}
