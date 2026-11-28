variable "project_id" {
  description = "Project the dashboards and alert policies live in (monitoring.googleapis.com enabled)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6 to 30 characters, contain only lowercase letters, numbers, and hyphens, start with a letter, and not end with a hyphen."
  }
}

variable "dashboards" {
  description = "Dashboards keyed by a stable label; each value is a dashboard JSON document (`jsonencode({...})` of the Monitoring API Dashboard object)."
  type        = map(string)
  nullable    = false
  default     = {}

  validation {
    condition     = alltrue([for d in values(var.dashboards) : can(jsondecode(d).displayName)])
    error_message = "each dashboard must be a JSON document with a displayName."
  }
}

variable "threshold_alerts" {
  description = <<-EOT
    Metric-threshold alert policies keyed by a stable label. Each fires when the aligned/reduced time series
    crosses `threshold` for `duration`.
      - `filter`          — Monitoring filter selecting the metric and resource.
      - `comparison`      — COMPARISON_GT, COMPARISON_GE, COMPARISON_LT, COMPARISON_LE, ...
      - `aligner`         — per-series aligner, e.g. ALIGN_RATE, ALIGN_DELTA, ALIGN_PERCENTILE_95.
      - `reducer`         — cross-series reducer, e.g. REDUCE_SUM; null keeps each series separate.
      - `group_by`        — label fields kept by the reducer.
      - `documentation`   — Markdown shown in the incident; say what to look at first.
      - `auto_close`      — e.g. "1800s".
  EOT
  type = map(object({
    display_name    = string
    filter          = string
    comparison      = optional(string, "COMPARISON_GT")
    threshold       = number
    duration        = optional(string, "300s")
    alignment       = optional(string, "300s")
    aligner         = optional(string, "ALIGN_RATE")
    reducer         = optional(string)
    group_by        = optional(list(string), [])
    trigger_count   = optional(number, 1)
    documentation   = optional(string, "")
    severity        = optional(string, "WARNING")
    auto_close      = optional(string, "1800s")
    enabled         = optional(bool, true)
    channel_ids     = optional(list(string))
    evaluate_absent = optional(bool, false)
  }))
  nullable = false
  default  = {}

  validation {
    condition = alltrue([
      for a in values(var.threshold_alerts) :
      contains(["COMPARISON_GT", "COMPARISON_GE", "COMPARISON_LT", "COMPARISON_LE", "COMPARISON_EQ", "COMPARISON_NE"], a.comparison)
    ])
    error_message = "comparison must be one of COMPARISON_GT, GE, LT, LE, EQ, NE."
  }

  validation {
    condition     = alltrue([for a in values(var.threshold_alerts) : contains(["CRITICAL", "ERROR", "WARNING"], a.severity)])
    error_message = "severity must be CRITICAL, ERROR or WARNING."
  }
}

variable "log_match_alerts" {
  description = <<-EOT
    Log-match alert policies keyed by a stable label: fire whenever a log entry matches `filter`
    (e.g. a Model Armor block or an IAM denial). `rate_limit` throttles notifications, e.g. "300s".
  EOT
  type = map(object({
    display_name  = string
    filter        = string
    documentation = optional(string, "")
    severity      = optional(string, "WARNING")
    rate_limit    = optional(string, "300s")
    auto_close    = optional(string, "1800s")
    enabled       = optional(bool, true)
    channel_ids   = optional(list(string))
  }))
  nullable = false
  default  = {}
}

variable "notification_channel_ids" {
  description = "Default notification channels (resource names) for every alert that doesn't set its own `channel_ids`."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "user_labels" {
  description = "Labels applied to every alert policy."
  type        = map(string)
  nullable    = false
  default     = {}
}
