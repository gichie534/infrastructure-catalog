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
  description = "GCP project (iam, storage and bigquery APIs enabled)."
  type        = string
}

variable "name" {
  description = "Name prefix; override per run to avoid collisions."
  type        = string
  default     = "piam-example"
}

# A throwaway service account as the member, plus one bucket and one dataset to scope grants to.
resource "google_service_account" "reader" {
  project      = var.project_id
  account_id   = substr(var.name, 0, 30)
  display_name = "principal-iam example reader"
}

# A second account the reader may impersonate (mint short-lived tokens for).
resource "google_service_account" "target" {
  project      = var.project_id
  account_id   = substr("${var.name}-tgt", 0, 30)
  display_name = "principal-iam example impersonation target"
}

resource "google_storage_bucket" "docs" {
  project                     = var.project_id
  name                        = "${var.project_id}-${var.name}"
  location                    = "US"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = true
}

resource "google_bigquery_dataset" "analytics" {
  project                    = var.project_id
  dataset_id                 = replace(var.name, "-", "_")
  location                   = "US"
  delete_contents_on_destroy = true
}

module "reader_access" {
  source = "../../"

  project_id = var.project_id
  member     = "serviceAccount:${google_service_account.reader.email}"

  project_roles = ["roles/bigquery.jobUser"]

  bucket_roles = {
    docs = { bucket = google_storage_bucket.docs.name, role = "roles/storage.objectViewer" }
  }

  bigquery_dataset_roles = {
    analytics = { dataset_id = google_bigquery_dataset.analytics.dataset_id, role = "roles/bigquery.dataViewer" }
  }

  service_account_roles = {
    target = { service_account = google_service_account.target.name }
  }
}

output "member" {
  description = "Member that received the grants."
  value       = module.reader_access.member
}

output "project_roles" {
  description = "Project roles granted."
  value       = module.reader_access.project_roles
}

output "grants" {
  description = "Resource-scoped grants."
  value       = module.reader_access.grants
}
