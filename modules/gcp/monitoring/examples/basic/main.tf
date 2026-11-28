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
  description = "GCP project (monitoring.googleapis.com and logging.googleapis.com enabled)."
  type        = string
}

variable "name" {
  description = "Name prefix; override per run to avoid collisions."
  type        = string
  default     = "monitoring-example"
}

# One dashboard, one threshold alert (Cloud Run 5xx rate) and one log-match alert (IAM permission denied).
# No notification channels: the policies exist and evaluate, they just notify nobody.
module "monitoring" {
  source = "../../"

  project_id = var.project_id

  dashboards = {
    overview = jsonencode({
      displayName = "${var.name} overview"
      mosaicLayout = {
        columns = 12
        tiles = [{
          width  = 6
          height = 4
          widget = {
            title = "Cloud Run requests"
            xyChart = {
              dataSets = [{
                timeSeriesQuery = {
                  timeSeriesFilter = {
                    filter      = "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\""
                    aggregation = { alignmentPeriod = "60s", perSeriesAligner = "ALIGN_RATE", crossSeriesReducer = "REDUCE_SUM" }
                  }
                }
              }]
            }
          }
        }]
      }
    })
  }

  threshold_alerts = {
    run_5xx = {
      display_name = "${var.name}: Cloud Run 5xx"
      filter       = "metric.type=\"run.googleapis.com/request_count\" resource.type=\"cloud_run_revision\" metric.labels.response_code_class=\"5xx\""
      threshold    = 0.1
      reducer      = "REDUCE_SUM"
      group_by     = ["resource.labels.service_name"]
    }
  }

  log_match_alerts = {
    permission_denied = {
      display_name = "${var.name}: permission denied"
      filter       = "protoPayload.status.code=7 AND logName:\"cloudaudit.googleapis.com\""
    }
  }

  user_labels = {
    example = "basic"
  }
}

output "dashboard_ids" {
  description = "Dashboard IDs."
  value       = module.monitoring.dashboard_ids
}

output "alert_policy_ids" {
  description = "Alert policy names."
  value       = module.monitoring.alert_policy_ids
}
