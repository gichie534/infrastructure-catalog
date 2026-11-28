# gcp/monitoring

**Dashboards and alert policies** for a workload, without any knowledge of the workload. Callers pass
dashboard JSON and Monitoring or Logging filters.

Two alert shapes cover most cases:

- **`threshold_alerts`** fire on a metric crossing a threshold (5xx rate, p95 latency, request volume).
- **`log_match_alerts`** fire on a specific log entry (a Model Armor block, an IAM permission denial).

## Things worth knowing

- **Workload knowledge stays in the lab.** Metric types, label values and thresholds are inputs. The same
  module serves Cloud Run, Agent Runtime (`aiplatform.googleapis.com/reasoning_engine/*`) or anything
  else that emits metrics.
- **Log-match alerts need a rate limit.** `rate_limit` (default 5 minutes) is mandatory for
  `condition_matched_log` and throttles notifications.
- **Write dashboard JSON the way the API returns it.** The provider suppresses server-added fields, but a
  field you set to its default (for example `"columns": 48`) can still show up as a perpetual diff. Omit
  defaults.
- **No channels means no notifications.** Policies still evaluate and open incidents. Pass
  `notification_channel_ids` (see `gcp/notification-channels`) to get emails.

## Usage

```hcl
module "monitoring" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/monitoring?ref=gcp-monitoring-v0.1.0"

  project_id               = "my-project"
  notification_channel_ids = module.channels.ids

  threshold_alerts = {
    agent_5xx = {
      display_name = "Agent 5xx"
      filter       = "metric.type=\"aiplatform.googleapis.com/reasoning_engine/request_count\" resource.type=\"aiplatform.googleapis.com/ReasoningEngine\" metric.labels.response_code_class=\"5xx\""
      threshold    = 0
      aligner      = "ALIGN_DELTA"
      reducer      = "REDUCE_SUM"
    }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 8.12 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 8.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_monitoring_alert_policy.log_match](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/monitoring_alert_policy) | resource |
| [google_monitoring_alert_policy.threshold](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/monitoring_alert_policy) | resource |
| [google_monitoring_dashboard.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/monitoring_dashboard) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_dashboards"></a> [dashboards](#input\_dashboards) | Dashboards keyed by a stable label; each value is a dashboard JSON document (`jsonencode({...})` of the Monitoring API Dashboard object). | `map(string)` | `{}` | no |
| <a name="input_log_match_alerts"></a> [log\_match\_alerts](#input\_log\_match\_alerts) | Log-match alert policies keyed by a stable label: fire whenever a log entry matches `filter`<br/>(e.g. a Model Armor block or an IAM denial). `rate_limit` throttles notifications, e.g. "300s". | <pre>map(object({<br/>    display_name  = string<br/>    filter        = string<br/>    documentation = optional(string, "")<br/>    severity      = optional(string, "WARNING")<br/>    rate_limit    = optional(string, "300s")<br/>    auto_close    = optional(string, "1800s")<br/>    enabled       = optional(bool, true)<br/>    channel_ids   = optional(list(string))<br/>  }))</pre> | `{}` | no |
| <a name="input_notification_channel_ids"></a> [notification\_channel\_ids](#input\_notification\_channel\_ids) | Default notification channels (resource names) for every alert that doesn't set its own `channel_ids`. | `list(string)` | `[]` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project the dashboards and alert policies live in (monitoring.googleapis.com enabled). | `string` | n/a | yes |
| <a name="input_threshold_alerts"></a> [threshold\_alerts](#input\_threshold\_alerts) | Metric-threshold alert policies keyed by a stable label. Each fires when the aligned/reduced time series<br/>crosses `threshold` for `duration`.<br/>  - `filter`          — Monitoring filter selecting the metric and resource.<br/>  - `comparison`      — COMPARISON\_GT, COMPARISON\_GE, COMPARISON\_LT, COMPARISON\_LE, ...<br/>  - `aligner`         — per-series aligner, e.g. ALIGN\_RATE, ALIGN\_DELTA, ALIGN\_PERCENTILE\_95.<br/>  - `reducer`         — cross-series reducer, e.g. REDUCE\_SUM; null keeps each series separate.<br/>  - `group_by`        — label fields kept by the reducer.<br/>  - `documentation`   — Markdown shown in the incident; say what to look at first.<br/>  - `auto_close`      — e.g. "1800s". | <pre>map(object({<br/>    display_name    = string<br/>    filter          = string<br/>    comparison      = optional(string, "COMPARISON_GT")<br/>    threshold       = number<br/>    duration        = optional(string, "300s")<br/>    alignment       = optional(string, "300s")<br/>    aligner         = optional(string, "ALIGN_RATE")<br/>    reducer         = optional(string)<br/>    group_by        = optional(list(string), [])<br/>    trigger_count   = optional(number, 1)<br/>    documentation   = optional(string, "")<br/>    severity        = optional(string, "WARNING")<br/>    auto_close      = optional(string, "1800s")<br/>    enabled         = optional(bool, true)<br/>    channel_ids     = optional(list(string))<br/>    evaluate_absent = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_user_labels"></a> [user\_labels](#input\_user\_labels) | Labels applied to every alert policy. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_alert_policy_ids"></a> [alert\_policy\_ids](#output\_alert\_policy\_ids) | Alert policy resource names by label (threshold and log-match combined). |
| <a name="output_dashboard_ids"></a> [dashboard\_ids](#output\_dashboard\_ids) | Dashboard resource IDs by label. |
<!-- END_TF_DOCS -->
