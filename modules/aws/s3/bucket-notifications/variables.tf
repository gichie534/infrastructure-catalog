variable "bucket_id" {
  description = "Name (ID) of the S3 bucket to attach event notifications to."
  type        = string
  nullable    = false
}

variable "bucket_arn" {
  description = "ARN of the S3 bucket (used as source_arn on generated aws_lambda_permission resources)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^arn:aws[a-zA-Z-]*:s3:::[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.bucket_arn))
    error_message = "bucket_arn must be a valid S3 bucket ARN."
  }
}

variable "enable_eventbridge" {
  description = "Deliver bucket events to Amazon EventBridge in addition to any configured Lambda targets."
  type        = bool
  nullable    = false
  default     = false
}

variable "lambda_notifications" {
  description = "Map of S3-to-Lambda notification rules keyed by a stable rule ID. The module creates one aws_lambda_permission per unique target function automatically."
  type = map(object({
    function_name = string
    function_arn  = string
    events        = optional(list(string), ["s3:ObjectCreated:*"])
    filter_prefix = optional(string, null)
    filter_suffix = optional(string, null)
  }))
  nullable = false
  default  = {}
}
