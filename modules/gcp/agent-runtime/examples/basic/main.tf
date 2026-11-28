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
  region  = var.region
}

variable "project_id" {
  description = "GCP project to create the agent in (aiplatform.googleapis.com must be enabled)."
  type        = string
}

variable "region" {
  description = "Agent Runtime region."
  type        = string
  default     = "us-central1"
}

variable "display_name" {
  description = "Display name; override per run to avoid collisions."
  type        = string
  default     = "example-agent-shell"
}

# An agent "shell" with its own identity and a Memory Bank that extracts preferences.
# No code is deployed — the identity exists (and can be granted IAM) before the first revision ships.
module "agent" {
  source = "../../"

  project_id   = var.project_id
  region       = var.region
  display_name = var.display_name
  description  = "Example Agent Runtime instance created by the agent-runtime module."

  memory_bank = {
    default_ttl    = "2592000s"
    managed_topics = ["USER_PREFERENCES", "EXPLICIT_INSTRUCTIONS"]
    custom_topics = {
      reporting_preferences = "How the user likes figures reported: currency, rounding, period comparisons."
    }
  }

  force_destroy = true

  labels = {
    managed-by = "terraform"
    example    = "basic"
  }
}

output "engine_id" {
  description = "Reasoning engine ID."
  value       = module.agent.engine_id
}

output "resource_name" {
  description = "Full reasoning engine resource name."
  value       = module.agent.resource_name
}

output "principal" {
  description = "Agent identity principal."
  value       = module.agent.principal
}

output "project_principal_set" {
  description = "Principal set for every agent in the project."
  value       = module.agent.project_principal_set
}
