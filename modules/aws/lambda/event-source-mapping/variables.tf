variable "function_name" {
  description = "Name or ARN of the Lambda function to invoke when records arrive from the event source."
  type        = string
  nullable    = false
}

variable "event_source_arn" {
  description = "ARN of the stream or queue event source (e.g. Kinesis data stream, DynamoDB stream, or SQS queue)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^arn:aws[a-zA-Z-]*:(kinesis|sqs|dynamodb|kafka):", var.event_source_arn))
    error_message = "event_source_arn must be a valid Kinesis, SQS, DynamoDB, or MSK ARN."
  }
}

variable "enabled" {
  description = "Whether the event source mapping is active and polling records."
  type        = bool
  nullable    = false
  default     = true
}

variable "starting_position" {
  description = "Position in the stream to start reading from (TRIM_HORIZON, LATEST, or AT_TIMESTAMP). Leave null for SQS event sources."
  type        = string
  nullable    = true
  default     = "LATEST"

  validation {
    condition     = var.starting_position == null || contains(["TRIM_HORIZON", "LATEST", "AT_TIMESTAMP"], var.starting_position)
    error_message = "starting_position must be null, TRIM_HORIZON, LATEST, or AT_TIMESTAMP."
  }
}

variable "batch_size" {
  description = "Maximum number of records Lambda reads from the event source per invocation."
  type        = number
  nullable    = false
  default     = 100

  validation {
    condition     = var.batch_size >= 1 && var.batch_size <= 10000
    error_message = "batch_size must be between 1 and 10000."
  }
}

variable "maximum_batching_window_in_seconds" {
  description = "Maximum seconds to gather records before invoking the function (0-300)."
  type        = number
  nullable    = false
  default     = 0

  validation {
    condition     = var.maximum_batching_window_in_seconds >= 0 && var.maximum_batching_window_in_seconds <= 300
    error_message = "maximum_batching_window_in_seconds must be between 0 and 300."
  }
}

variable "bisect_batch_on_function_error" {
  description = "Split a failing stream batch in two and retry. Stream sources only; leave null for SQS."
  type        = bool
  nullable    = true
  default     = null
}

variable "maximum_retry_attempts" {
  description = "Maximum retry attempts on function error (-1 for infinite, 0-10000). Stream sources only; leave null for SQS."
  type        = number
  nullable    = true
  default     = null

  validation {
    condition     = var.maximum_retry_attempts == null || (var.maximum_retry_attempts >= -1 && var.maximum_retry_attempts <= 10000)
    error_message = "maximum_retry_attempts must be null or between -1 and 10000."
  }
}

variable "function_response_types" {
  description = "Optional response types supported by the function (e.g. [\"ReportBatchItemFailures\"])."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "destination_on_failure_arn" {
  description = "Optional SQS queue or SNS topic ARN to receive discarded stream records after retries are exhausted."
  type        = string
  nullable    = true
  default     = null
}

variable "filter_patterns" {
  description = "Optional list of JSON filter criteria pattern strings evaluated before invoking Lambda."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "tags" {
  description = "Tags applied to the event source mapping."
  type        = map(string)
  nullable    = false
  default     = {}
}
