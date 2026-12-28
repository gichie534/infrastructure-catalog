# aws/cloudwatch/monitoring

Service-agnostic Amazon CloudWatch dashboards, metric alarms, and log-pattern metric alarms with
shared default SNS action wiring (the AWS counterpart to `modules/gcp/monitoring`). Workload-specific
namespaces, dimensions, and widget definitions stay in the consuming lab.

## Usage

```hcl
module "monitoring" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/cloudwatch/monitoring?ref=aws-cloudwatch-monitoring-v0.1.0"

  default_alarm_actions = [module.alerts.arn]

  dashboards = {
    my-pipeline = jsonencode({
      widgets = [
        {
          type   = "metric"
          width  = 12
          height = 6
          properties = {
            region  = "us-east-1"
            title   = "Lambda Errors"
            metrics = [["AWS/Lambda", "Errors", "FunctionName", "my-fn"]]
          }
        }
      ]
    })
  }

  metric_alarms = {
    my-fn-errors = {
      description = "Triggers on any Lambda execution error."
      namespace   = "AWS/Lambda"
      metric_name = "Errors"
      dimensions  = { FunctionName = "my-fn" }
      threshold   = 1
    }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_cloudwatch_dashboard.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_dashboard) | resource |
| [aws_cloudwatch_log_metric_filter.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_metric_filter) | resource |
| [aws_cloudwatch_metric_alarm.log_match](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |
| [aws_cloudwatch_metric_alarm.metric](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_metric_alarm) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_dashboards"></a> [dashboards](#input\_dashboards) | CloudWatch dashboards keyed by dashboard name; each value is a dashboard JSON document (`jsonencode({ widgets = [...] })`). | `map(string)` | `{}` | no |
| <a name="input_default_alarm_actions"></a> [default\_alarm\_actions](#input\_default\_alarm\_actions) | Default SNS topic or action ARNs notified when any alarm enters ALARM state (overridable per alarm). | `list(string)` | `[]` | no |
| <a name="input_default_ok_actions"></a> [default\_ok\_actions](#input\_default\_ok\_actions) | Default SNS topic or action ARNs notified when any alarm recovers to OK state (overridable per alarm). | `list(string)` | `[]` | no |
| <a name="input_log_metric_alarms"></a> [log\_metric\_alarms](#input\_log\_metric\_alarms) | Log-pattern metric filters paired with CloudWatch alarms, keyed by alarm name. Fires when log<br/>entries in `log_group_name` matching `pattern` exceed `threshold` within `period`. | <pre>map(object({<br/>    description         = optional(string, "")<br/>    log_group_name      = string<br/>    pattern             = string<br/>    metric_namespace    = string<br/>    metric_name         = string<br/>    metric_value        = optional(string, "1")<br/>    period              = optional(number, 300)<br/>    evaluation_periods  = optional(number, 1)<br/>    comparison_operator = optional(string, "GreaterThanOrEqualToThreshold")<br/>    threshold           = number<br/>    treat_missing_data  = optional(string, "notBreaching")<br/>    alarm_actions       = optional(list(string), null)<br/>    ok_actions          = optional(list(string), null)<br/>    actions_enabled     = optional(bool, true)<br/>  }))</pre> | `{}` | no |
| <a name="input_metric_alarms"></a> [metric\_alarms](#input\_metric\_alarms) | Service-agnostic CloudWatch metric alarms keyed by alarm name. Each alarm monitors a standard or<br/>custom metric (`namespace`, `metric_name`, `dimensions`) and fires `alarm_actions` (falling back<br/>to `default_alarm_actions`) when `threshold` is crossed. | <pre>map(object({<br/>    description         = optional(string, "")<br/>    namespace           = string<br/>    metric_name         = string<br/>    dimensions          = optional(map(string), {})<br/>    statistic           = optional(string, "Sum")<br/>    extended_statistic  = optional(string, null)<br/>    period              = optional(number, 300)<br/>    evaluation_periods  = optional(number, 1)<br/>    datapoints_to_alarm = optional(number, null)<br/>    comparison_operator = optional(string, "GreaterThanOrEqualToThreshold")<br/>    threshold           = number<br/>    treat_missing_data  = optional(string, "notBreaching")<br/>    alarm_actions       = optional(list(string), null)<br/>    ok_actions          = optional(list(string), null)<br/>    actions_enabled     = optional(bool, true)<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every taggable alarm created by this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dashboard_arns"></a> [dashboard\_arns](#output\_dashboard\_arns) | Map of CloudWatch dashboard ARNs keyed by dashboard name. |
| <a name="output_log_metric_alarm_arns"></a> [log\_metric\_alarm\_arns](#output\_log\_metric\_alarm\_arns) | Map of log-match alarm ARNs keyed by alarm name. |
| <a name="output_metric_alarm_arns"></a> [metric\_alarm\_arns](#output\_metric\_alarm\_arns) | Map of metric alarm ARNs keyed by alarm name. |
<!-- END_TF_DOCS -->
