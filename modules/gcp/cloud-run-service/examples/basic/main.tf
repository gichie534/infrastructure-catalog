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
  description = "GCP project (run.googleapis.com and iam.googleapis.com enabled)."
  type        = string
}

variable "region" {
  description = "Cloud Run region."
  type        = string
  default     = "us-central1"
}

variable "name" {
  description = "Service name; override per run to avoid collisions."
  type        = string
  default     = "crs-example"
}

# Dedicated runtime identity and a second identity allowed to invoke the (private) service.
resource "google_service_account" "runtime" {
  project    = var.project_id
  account_id = substr("${var.name}-run", 0, 30)
}

resource "google_service_account" "caller" {
  project    = var.project_id
  account_id = substr("${var.name}-call", 0, 30)
}

module "service" {
  source = "../../"

  project_id            = var.project_id
  region                = var.region
  name                  = var.name
  service_account_email = google_service_account.runtime.email

  env = {
    GREETING = "hello from terraform"
  }

  invoker_members = {
    caller = "serviceAccount:${google_service_account.caller.email}"
  }

  deletion_protection = false

  labels = {
    managed-by = "terraform"
    example    = "basic"
  }
}

output "uri" {
  description = "Service URL."
  value       = module.service.uri
}

output "name" {
  description = "Service name."
  value       = module.service.name
}

output "invoker_members" {
  description = "Members allowed to invoke."
  value       = module.service.invoker_members
}

output "caller_email" {
  description = "The caller service account."
  value       = google_service_account.caller.email
}
