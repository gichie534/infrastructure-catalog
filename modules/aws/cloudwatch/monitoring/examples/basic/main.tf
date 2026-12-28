provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique base name for the example dashboard and alarm."
  type        = string
  default     = "example-cw-mon"
}

module "cloudwatch_monitoring" {
  source = "../../"

  dashboards = {
    (var.name) = jsonencode({
      widgets = [
        {
          type   = "text"
          x      = 0
          y      = 0
          width  = 12
          height = 3
          properties = {
            markdown = "# Example Monitoring Dashboard"
          }
        }
      ]
    })
  }

  metric_alarms = {
    "${var.name}-errors" = {
      description = "Example alarm on Lambda Errors."
      namespace   = "AWS/Lambda"
      metric_name = "Errors"
      dimensions  = { FunctionName = var.name }
      threshold   = 1
    }
  }

  tags = {
    Environment = "example"
  }
}

output "dashboard_arns" {
  value = module.cloudwatch_monitoring.dashboard_arns
}

output "metric_alarm_arns" {
  value = module.cloudwatch_monitoring.metric_alarm_arns
}
