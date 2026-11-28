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
  description = "GCP project enrolled in the Agent Gateway preview (networkservices, networksecurity, agentregistry, iap APIs enabled)."
  type        = string
}

variable "region" {
  description = "Gateway region."
  type        = string
  default     = "us-central1"
}

variable "name" {
  description = "Gateway name; override per run to avoid collisions."
  type        = string
  default     = "example-egress"
}

variable "egress_principal_set" {
  description = "Principal set allowed to egress, e.g. every agent in the project: principalSet://agents.global.org-<ORG>.system.id.goog/attribute.platformContainer/aiplatform/projects/<NUMBER>."
  type        = string
}

# An egress gateway in dry-run that lets the project's agents reach the regional Agent Platform endpoint and
# the BigQuery MCP server.
module "gateway" {
  source = "../../"

  project_id        = var.project_id
  region            = var.region
  name              = var.name
  egress_principals = [var.egress_principal_set]

  endpoints = {
    "${var.name}-aiplatform" = { url = "https://${var.region}-aiplatform.googleapis.com" }
  }

  mcp_servers = {
    "${var.name}-bigquery" = { url = "https://bigquery.googleapis.com/mcp" }
  }

  dry_run = true
}

output "gateway" {
  description = "Gateway resource name."
  value       = module.gateway.gateway
}

output "registered_destinations" {
  description = "Registered destinations."
  value       = module.gateway.registered_destinations
}
