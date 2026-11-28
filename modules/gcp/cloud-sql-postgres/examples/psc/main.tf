provider "google" {
  project = var.project_id
  region  = var.region
}

# A Private Service Connect instance with no VPC at all. It has no public IP and no peering; clients would
# reach it through a PSC endpoint they create against psc_service_attachment_link. This example creates no
# endpoint, so SQL runs only through Google's APIs: the Data API (and the Cloud SQL remote MCP server on top
# of it) and gcloud sql import/export.
module "cloud_sql" {
  source = "../../"

  name       = "example-pg-psc"
  project_id = var.project_id
  region     = var.region

  psc_enabled = true

  data_api_access = "ALLOW_DATA_API"

  # Examples/tests must be destroyable.
  deletion_protection = false
}
