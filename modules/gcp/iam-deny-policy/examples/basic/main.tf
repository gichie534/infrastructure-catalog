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
  description = "GCP project to attach the policy to (caller needs roles/iam.denyAdmin)."
  type        = string
}

variable "name" {
  description = "Policy ID; override per run to avoid collisions."
  type        = string
  default     = "example-deny"
}

# Nobody in the project may delete Cloud Storage buckets, and nobody may call Google MCP tools that write.
module "deny" {
  source = "../../"

  attachment_point = "cloudresourcemanager.googleapis.com/projects/${var.project_id}"
  name             = var.name
  display_name     = "Example guardrails"

  rules = [
    {
      description        = "Buckets are deleted by Terraform only."
      denied_principals  = ["principalSet://goog/public:all"]
      denied_permissions = ["storage.googleapis.com/buckets.delete"]
    },
    {
      description        = "Only read-only Google MCP tools may be called."
      denied_principals  = ["principalSet://goog/public:all"]
      denied_permissions = ["mcp.googleapis.com/tools.call"]
      denial_condition = {
        title      = "Deny read-write MCP tools"
        expression = "api.getAttribute('mcp.googleapis.com/tool.isReadOnly', false) == false"
      }
    },
  ]
}

output "name" {
  description = "Policy ID."
  value       = module.deny.name
}

output "rule_count" {
  description = "Number of rules."
  value       = module.deny.rule_count
}
