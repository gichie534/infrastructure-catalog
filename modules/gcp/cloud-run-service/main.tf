# A Cloud Run (v2) service whose *configuration* Terraform owns and whose *image* the deploy pipeline owns.
#
# Terraform sets the runtime identity, env, scaling, timeouts, ingress and who may invoke it. The image is
# only used at creation (`bootstrap_image`); afterwards a pipeline runs `gcloud run deploy --image ...` and
# Terraform ignores the image (and the client fields gcloud stamps on the service). Without that split,
# every `terraform apply` would roll the service back to whatever image Terraform last saw.
resource "google_cloud_run_v2_service" "this" {
  project  = var.project_id
  location = var.region
  name     = var.name
  labels   = var.labels

  ingress              = var.ingress
  invoker_iam_disabled = var.allow_unauthenticated
  deletion_protection  = var.deletion_protection

  template {
    service_account                  = var.service_account_email
    timeout                          = var.timeout
    max_instance_request_concurrency = var.concurrency

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }

    containers {
      image = var.bootstrap_image

      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
        cpu_idle = var.cpu_idle
      }

      dynamic "env" {
        for_each = var.env
        content {
          name  = env.key
          value = env.value
        }
      }
    }
  }

  lifecycle {
    ignore_changes = [
      template[0].containers[0].image,
      client,
      client_version,
    ]
  }
}

resource "google_cloud_run_v2_service_iam_member" "invoker" {
  for_each = var.invoker_members

  project  = var.project_id
  location = var.region
  name     = google_cloud_run_v2_service.this.name
  role     = "roles/run.invoker"
  member   = each.value
}
