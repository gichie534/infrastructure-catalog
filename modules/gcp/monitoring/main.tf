# Dashboards plus two kinds of alert policy that cover most workloads:
#   - threshold alerts on a metric (error rate, latency percentile, request volume), and
#   - log-match alerts that fire on a specific log entry (a guardrail block, an IAM denial).
#
# The module knows nothing about any particular service: callers pass Monitoring filters. That keeps
# workload knowledge (metric names, label values) in the lab that owns the workload.
resource "google_monitoring_dashboard" "this" {
  for_each = var.dashboards

  project        = var.project_id
  dashboard_json = each.value
}

resource "google_monitoring_alert_policy" "threshold" {
  for_each = var.threshold_alerts

  project      = var.project_id
  display_name = each.value.display_name
  combiner     = "OR"
  enabled      = each.value.enabled
  severity     = each.value.severity
  user_labels  = var.user_labels

  notification_channels = each.value.channel_ids != null ? each.value.channel_ids : var.notification_channel_ids

  conditions {
    display_name = each.value.display_name

    condition_threshold {
      filter          = each.value.filter
      comparison      = each.value.comparison
      threshold_value = each.value.threshold
      duration        = each.value.duration

      trigger {
        count = each.value.trigger_count
      }

      aggregations {
        alignment_period     = each.value.alignment
        per_series_aligner   = each.value.aligner
        cross_series_reducer = each.value.reducer
        group_by_fields      = each.value.reducer == null ? null : each.value.group_by
      }

      evaluation_missing_data = each.value.evaluate_absent ? "EVALUATION_MISSING_DATA_ACTIVE" : null
    }
  }

  alert_strategy {
    auto_close = each.value.auto_close
  }

  documentation {
    content   = each.value.documentation
    mime_type = "text/markdown"
  }
}

resource "google_monitoring_alert_policy" "log_match" {
  for_each = var.log_match_alerts

  project      = var.project_id
  display_name = each.value.display_name
  combiner     = "OR"
  enabled      = each.value.enabled
  severity     = each.value.severity
  user_labels  = var.user_labels

  notification_channels = each.value.channel_ids != null ? each.value.channel_ids : var.notification_channel_ids

  conditions {
    display_name = each.value.display_name

    condition_matched_log {
      filter = each.value.filter
    }
  }

  alert_strategy {
    auto_close = each.value.auto_close

    # Required for log-match conditions.
    notification_rate_limit {
      period = each.value.rate_limit
    }
  }

  documentation {
    content   = each.value.documentation
    mime_type = "text/markdown"
  }
}
