# Connects a streaming or queue event source (Kinesis, DynamoDB Streams, SQS, MSK) to a Lambda
# function. The module owns only the mapping — the function, its execution role permissions to read
# the source, and the source itself are owned by their respective modules and wired in by the
# consumer.

resource "aws_lambda_event_source_mapping" "this" {
  function_name                      = var.function_name
  event_source_arn                   = var.event_source_arn
  enabled                            = var.enabled
  starting_position                  = var.starting_position
  batch_size                         = var.batch_size
  maximum_batching_window_in_seconds = var.maximum_batching_window_in_seconds
  bisect_batch_on_function_error     = var.bisect_batch_on_function_error
  maximum_retry_attempts             = var.maximum_retry_attempts
  function_response_types            = length(var.function_response_types) > 0 ? var.function_response_types : null

  dynamic "destination_config" {
    for_each = var.destination_on_failure_arn != null ? [var.destination_on_failure_arn] : []
    content {
      on_failure {
        destination_arn = destination_config.value
      }
    }
  }

  dynamic "filter_criteria" {
    for_each = length(var.filter_patterns) > 0 ? [1] : []
    content {
      dynamic "filter" {
        for_each = var.filter_patterns
        content {
          pattern = filter.value
        }
      }
    }
  }

  tags = var.tags
}
