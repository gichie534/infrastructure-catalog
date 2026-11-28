output "gateway" {
  description = "Gateway resource name (`projects/<p>/locations/<region>/agentGateways/<name>`) — what an agent's `agent_gateway.egress` takes."
  value       = "projects/${var.project_id}/locations/${var.region}/agentGateways/${google_network_services_agent_gateway.this.name}"
}

output "id" {
  description = "Terraform ID of the gateway."
  value       = google_network_services_agent_gateway.this.id
}

output "registry" {
  description = "Agent Registry the gateway checks destinations against."
  value       = local.registry
}

output "registered_destinations" {
  description = "Registry resource names of every registered endpoint and MCP server, by service ID."
  value = merge(
    { for k, s in google_agent_registry_service.endpoint : k => s.registry_resource },
    { for k, s in google_agent_registry_service.mcp : k => s.registry_resource },
  )
}

output "dry_run" {
  description = "Whether IAP authorization only audits (true) or enforces (false)."
  value       = var.dry_run
}
