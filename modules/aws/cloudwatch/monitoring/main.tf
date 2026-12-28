# Service-agnostic Amazon CloudWatch monitoring building block (AWS twin of gcp/monitoring):
#   - dashboards from caller-supplied widget JSON,
#   - metric alarms on any AWS or custom namespace, and
#   - log-pattern metric filters paired with threshold alarms.
#
# The module knows nothing about any specific AWS workload — callers pass metric namespaces,
# dimensions, and dashboard layouts from the lab that owns those resources.

resource "aws_cloudwatch_dashboard" "this" {
  for_each = var.dashboards

  dashboard_name = each.key
  dashboard_body = each.value
}

resource "aws_cloudwatch_metric_alarm" "metric" {
  for_each = var.metric_alarms

  alarm_name          = each.key
  alarm_description   = each.value.description
  namespace           = each.value.namespace
  metric_name         = each.value.metric_name
  dimensions          = each.value.dimensions
  statistic           = each.value.extended_statistic == null ? each.value.statistic : null
  extended_statistic  = each.value.extended_statistic
  period              = each.value.period
  evaluation_periods  = each.value.evaluation_periods
  datapoints_to_alarm = each.value.datapoints_to_alarm
  comparison_operator = each.value.comparison_operator
  threshold           = each.value.threshold
  treat_missing_data  = each.value.treat_missing_data
  actions_enabled     = each.value.actions_enabled
  alarm_actions       = each.value.alarm_actions != null ? each.value.alarm_actions : var.default_alarm_actions
  ok_actions          = each.value.ok_actions != null ? each.value.ok_actions : var.default_ok_actions

  tags = var.tags
}

resource "aws_cloudwatch_log_metric_filter" "this" {
  for_each = var.log_metric_alarms

  name           = "${each.key}-filter"
  pattern        = each.value.pattern
  log_group_name = each.value.log_group_name

  metric_transformation {
    name          = each.value.metric_name
    namespace     = each.value.metric_namespace
    value         = each.value.metric_value
    default_value = "0"
  }
}

resource "aws_cloudwatch_metric_alarm" "log_match" {
  for_each = var.log_metric_alarms

  alarm_name          = each.key
  alarm_description   = each.value.description
  namespace           = each.value.metric_namespace
  metric_name         = each.value.metric_name
  statistic           = "Sum"
  period              = each.value.period
  evaluation_periods  = each.value.evaluation_periods
  comparison_operator = each.value.comparison_operator
  threshold           = each.value.threshold
  treat_missing_data  = each.value.treat_missing_data
  actions_enabled     = each.value.actions_enabled
  alarm_actions       = each.value.alarm_actions != null ? each.value.alarm_actions : var.default_alarm_actions
  ok_actions          = each.value.ok_actions != null ? each.value.ok_actions : var.default_ok_actions

  tags = var.tags

  depends_on = [aws_cloudwatch_log_metric_filter.this]
}
