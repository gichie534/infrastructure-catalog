terraform {
  required_version = "~> 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}

provider "google" {
  project = var.project_id
}

variable "project_id" {
  description = "GCP project (modelarmor.googleapis.com enabled). Its existing floor setting is taken over."
  type        = string
}

# Block prompt injection and unsafe content on Gemini calls; log (don't block) findings on Google MCP traffic.
module "floor" {
  source = "../../"

  parent = "projects/${var.project_id}"

  ai_platform        = { mode = "INSPECT_AND_BLOCK" }
  google_mcp_servers = { mode = "INSPECT_ONLY" }
  prompt_injection   = { confidence_level = "MEDIUM_AND_ABOVE" }
}

output "name" {
  description = "Floor setting resource name."
  value       = module.floor.name
}

output "integrated_services" {
  description = "Integrated services enforced."
  value       = module.floor.integrated_services
}
