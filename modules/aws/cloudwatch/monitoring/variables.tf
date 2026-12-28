variable "dashboards" {
  description = "CloudWatch dashboards keyed by dashboard name; each value is a dashboard JSON document (`jsonencode({ widgets = [...] })`)."
  type        = map(string)
  nullable    = false
  default     = {}

  validation {
    condition     = alltrue([for d in values(var.dashboards) : can(jsondecode(d).widgets)])
    error_message = "each dashboard value must be valid JSON containing a top-level `widgets` list."
  }
}

variable "metric_alarms" {
  description = <<-EOT
    Service-agnostic CloudWatch metric alarms keyed by alarm name. Each alarm monitors a standard or
    custom metric (`namespace`, `metric_name`, `dimensions`) and fires `alarm_actions` (falling back
    to `default_alarm_actions`) when `threshold` is crossed.
  EOT
  type = map(object({
    description         = optional(string, "")
    namespace           = string
    metric_name         = string
    dimensions          = optional(map(string), {})
    statistic           = optional(string, "Sum")
    extended_statistic  = optional(string, null)
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
    datapoints_to_alarm = optional(number, null)
    comparison_operator = optional(string, "GreaterThanOrEqualToThreshold")
    threshold           = number
    treat_missing_data  = optional(string, "notBreaching")
    alarm_actions       = optional(list(string), null)
    ok_actions          = optional(list(string), null)
    actions_enabled     = optional(bool, true)
  }))
  nullable = false
  default  = {}

  validation {
    condition = alltrue([
      for a in values(var.metric_alarms) : contains([
        "GreaterThanOrEqualToThreshold",
        "GreaterThanThreshold",
        "LessThanThreshold",
        "LessThanOrEqualToThreshold",
      ], a.comparison_operator)
    ])
    error_message = "comparison_operator must be a valid CloudWatch threshold comparison operator."
  }

  validation {
    condition = alltrue([
      for a in values(var.metric_alarms) : contains([
        "missing",
        "ignore",
        "breaching",
        "notBreaching",
      ], a.treat_missing_data)
    ])
    error_message = "treat_missing_data must be one of missing, ignore, breaching, or notBreaching."
  }
}

variable "log_metric_alarms" {
  description = <<-EOT
    Log-pattern metric filters paired with CloudWatch alarms, keyed by alarm name. Fires when log
    entries in `log_group_name` matching `pattern` exceed `threshold` within `period`.
  EOT
  type = map(object({
    description         = optional(string, "")
    log_group_name      = string
    pattern             = string
    metric_namespace    = string
    metric_name         = string
    metric_value        = optional(string, "1")
    period              = optional(number, 300)
    evaluation_periods  = optional(number, 1)
    comparison_operator = optional(string, "GreaterThanOrEqualToThreshold")
    threshold           = number
    treat_missing_data  = optional(string, "notBreaching")
    alarm_actions       = optional(list(string), null)
    ok_actions          = optional(list(string), null)
    actions_enabled     = optional(bool, true)
  }))
  nullable = false
  default  = {}
}

variable "default_alarm_actions" {
  description = "Default SNS topic or action ARNs notified when any alarm enters ALARM state (overridable per alarm)."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "default_ok_actions" {
  description = "Default SNS topic or action ARNs notified when any alarm recovers to OK state (overridable per alarm)."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "tags" {
  description = "Tags applied to every taggable alarm created by this module."
  type        = map(string)
  nullable    = false
  default     = {}
}
