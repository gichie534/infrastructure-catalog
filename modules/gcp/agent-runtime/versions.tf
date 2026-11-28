terraform {
  # 1.5 for `optional()` attribute defaults in object variables.
  required_version = "~> 1.5"

  required_providers {
    google = {
      source = "hashicorp/google"
      # 8.x carries `spec.identity_type`, `deployment_spec.agent_gateway_config` and the Memory Bank
      # `context_spec` on google_vertex_ai_reasoning_engine in the GA provider.
      version = "~> 8.12"
    }
  }
}
