output "id" {
  description = "Terraform ID of the reasoning engine."
  value       = google_vertex_ai_reasoning_engine.this.id
}

output "engine_id" {
  description = "Numeric reasoning engine ID (the last path segment). The deploy pipeline needs this to push revisions."
  value       = local.engine_id
}

output "resource_name" {
  description = "Full resource name `projects/<project>/locations/<region>/reasoningEngines/<id>` — what clients query."
  value       = local.resource_name
}

output "region" {
  description = "Region the agent runs in."
  value       = var.region
}

output "query_url" {
  description = "REST endpoint for `:query` (class methods such as async_create_session)."
  value       = "https://${var.region}-aiplatform.googleapis.com/v1/${local.resource_name}:query"
}

output "stream_query_url" {
  description = "REST endpoint for `:streamQuery?alt=sse` (async_stream_query)."
  value       = "https://${var.region}-aiplatform.googleapis.com/v1/${local.resource_name}:streamQuery?alt=sse"
}

output "effective_identity" {
  description = "The agent identity as reported by the platform (SPIFFE path, without the principal:// scheme)."
  value       = local.effective_identity
}

output "principal" {
  description = "IAM member string for THIS agent (`principal://...`). Grant data access to this, not to a service account."
  value       = "principal://${local.effective_identity}"
}

output "project_principal_set" {
  description = "IAM member string for EVERY Agent Runtime agent in the project (`principalSet://.../attribute.platformContainer/aiplatform/projects/<number>`). Survives engine re-creation — use it for baseline, non-sensitive grants."
  value       = "principalSet://${local.trust_domain}/attribute.platformContainer/aiplatform/projects/${local.project_number}"
}

output "trust_domain" {
  description = "Agent identity trust domain (`agents.global.org-<ORG_ID>.system.id.goog` or `agents.global.proj-<NUMBER>.system.id.goog`)."
  value       = local.trust_domain
}

output "invoker_members" {
  description = "Members granted invoker_role on the engine."
  value       = sort([for m in google_vertex_ai_reasoning_engine_iam_member.invoker : m.member])
}
