variable "name" {
  description = "Name of the SageMaker Feature Group (1-64 alphanumeric or hyphen chars)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9](-*[a-zA-Z0-9]){0,63}$", var.name))
    error_message = "name must be 1-64 alphanumeric characters or hyphens, starting and ending with an alphanumeric character."
  }
}

variable "description" {
  description = "Human-readable description of the Feature Group."
  type        = string
  nullable    = false
  default     = ""
}

variable "role_arn" {
  description = "IAM role ARN assumed by SageMaker Feature Store to write to the S3 offline store and Glue Data Catalog."
  type        = string
  nullable    = false
}

variable "record_identifier_feature_name" {
  description = "Name of the feature that uniquely identifies each record (must appear in `features`)."
  type        = string
  nullable    = false
}

variable "event_time_feature_name" {
  description = "Name of the feature recording the event timestamp (must appear in `features` as String or Fractional)."
  type        = string
  nullable    = false
}

variable "features" {
  description = "Ordered list of feature definitions (`type` must be Integral, Fractional, or String)."
  type = list(object({
    name = string
    type = string
  }))
  nullable = false

  validation {
    condition     = length(var.features) >= 2 && alltrue([for f in var.features : contains(["Integral", "Fractional", "String"], f.type)])
    error_message = "features must contain at least 2 entries, each with type Integral, Fractional, or String."
  }
}

variable "offline_store_s3_uri" {
  description = "S3 URI for the offline feature store (e.g. s3://my-bucket/feature-store/). Null disables the offline store."
  type        = string
  nullable    = true
  default     = null

  validation {
    condition     = var.offline_store_s3_uri == null || can(regex("^s3://[a-z0-9][a-z0-9.-]{1,61}[a-z0-9](/.*)?$", var.offline_store_s3_uri))
    error_message = "offline_store_s3_uri must be null or a valid s3:// URI."
  }
}

variable "offline_store_kms_key_id" {
  description = "Optional KMS key ID or ARN encrypting offline store Parquet files in S3."
  type        = string
  nullable    = true
  default     = null
}

variable "disable_glue_table_creation" {
  description = "When false (default), SageMaker automatically registers a Glue Data Catalog table for the offline store."
  type        = bool
  nullable    = false
  default     = false
}

variable "enable_online_store" {
  description = "Enable the low-latency online feature store alongside (or instead of) the offline store."
  type        = bool
  nullable    = false
  default     = false
}

variable "tags" {
  description = "Tags applied to the SageMaker Feature Group."
  type        = map(string)
  nullable    = false
  default     = {}
}
