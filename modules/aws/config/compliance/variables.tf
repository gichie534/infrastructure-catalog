variable "name" {
  description = "Name applied to the AWS Config configuration recorder, delivery channel, and IAM service role."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{1,64}$", var.name))
    error_message = "name must be 1-64 characters of alphanumerics, underscores, or hyphens."
  }
}

variable "delivery_bucket_name" {
  description = "Name of the S3 bucket where AWS Config writes configuration snapshots and history."
  type        = string
  nullable    = false
}

variable "delivery_bucket_arn" {
  description = "ARN of the S3 delivery bucket (used to scope the Config service role's S3 permissions)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^arn:aws[a-zA-Z-]*:s3:::[a-z0-9][a-z0-9.-]{1,61}[a-z0-9]$", var.delivery_bucket_arn))
    error_message = "delivery_bucket_arn must be a valid S3 bucket ARN."
  }
}

variable "delivery_prefix" {
  description = "Optional S3 key prefix for AWS Config delivery objects."
  type        = string
  nullable    = true
  default     = "aws-config"
}

variable "delivery_frequency" {
  description = "Snapshot delivery frequency: One_Hour, Three_Hours, Six_Hours, Twelve_Hours, or TwentyFour_Hours."
  type        = string
  nullable    = false
  default     = "TwentyFour_Hours"

  validation {
    condition     = contains(["One_Hour", "Three_Hours", "Six_Hours", "Twelve_Hours", "TwentyFour_Hours"], var.delivery_frequency)
    error_message = "delivery_frequency must be One_Hour, Three_Hours, Six_Hours, Twelve_Hours, or TwentyFour_Hours."
  }
}

variable "record_all_supported" {
  description = "Record all supported AWS resource types. Set false and provide `resource_types` to limit recording cost to targeted services."
  type        = bool
  nullable    = false
  default     = false
}

variable "include_global_resource_types" {
  description = "Include global IAM resources when `record_all_supported` is true."
  type        = bool
  nullable    = false
  default     = false
}

variable "resource_types" {
  description = "Explicit AWS Config resource types to record when `record_all_supported` is false (e.g. AWS::S3::Bucket, AWS::Lambda::Function)."
  type        = list(string)
  nullable    = false
  default = [
    "AWS::S3::Bucket",
    "AWS::Lambda::Function",
  ]
}

variable "is_enabled" {
  description = "Whether the configuration recorder is actively recording."
  type        = bool
  nullable    = false
  default     = true
}

variable "managed_rules" {
  description = "Map of AWS Managed Config Rules keyed by rule name."
  type = map(object({
    description       = optional(string, "")
    source_identifier = string
    resource_types    = optional(list(string), [])
    input_parameters  = optional(string, null)
  }))
  nullable = false
  default  = {}
}

variable "tags" {
  description = "Tags applied to taggable resources created by this module (IAM role and Config rules)."
  type        = map(string)
  nullable    = false
  default     = {}
}
