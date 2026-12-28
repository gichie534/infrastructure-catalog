variable "name" {
  description = "Name of the Amazon Athena workgroup."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9._-]{1,128}$", var.name))
    error_message = "name must be 1-128 characters of alphanumerics, dots, underscores, or hyphens."
  }
}

variable "description" {
  description = "Optional human-readable description for the workgroup."
  type        = string
  nullable    = false
  default     = ""
}

variable "output_location" {
  description = "S3 URI where Athena writes query result files (e.g. s3://my-bucket/athena-results/)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^s3://[a-z0-9][a-z0-9.-]{1,61}[a-z0-9](/.*)?$", var.output_location))
    error_message = "output_location must be a valid s3:// URI."
  }
}

variable "encryption_option" {
  description = "Encryption for Athena query results in S3: SSE_S3 (default), SSE_KMS, or CSE_KMS."
  type        = string
  nullable    = false
  default     = "SSE_S3"

  validation {
    condition     = contains(["SSE_S3", "SSE_KMS", "CSE_KMS"], var.encryption_option)
    error_message = "encryption_option must be SSE_S3, SSE_KMS, or CSE_KMS."
  }
}

variable "kms_key_arn" {
  description = "KMS key ARN used when encryption_option is SSE_KMS or CSE_KMS. Leave null for SSE_S3."
  type        = string
  nullable    = true
  default     = null
}

variable "bytes_scanned_cutoff_per_query" {
  description = "Per-query data scan cap in bytes (FinOps guardrail; minimum 10485760 = 10 MiB). Default 1 GiB."
  type        = number
  nullable    = true
  default     = 1073741824

  validation {
    condition     = var.bytes_scanned_cutoff_per_query == null || var.bytes_scanned_cutoff_per_query >= 10485760
    error_message = "bytes_scanned_cutoff_per_query must be null or at least 10485760 (10 MiB)."
  }
}

variable "enforce_workgroup_configuration" {
  description = "Force all queries in this workgroup to use its output location, encryption, and scan cap."
  type        = bool
  nullable    = false
  default     = true
}

variable "publish_cloudwatch_metrics_enabled" {
  description = "Publish query execution metrics to Amazon CloudWatch."
  type        = bool
  nullable    = false
  default     = true
}

variable "force_destroy" {
  description = "Allow Terraform/OpenTofu to delete the workgroup even when it contains saved named queries."
  type        = bool
  nullable    = false
  default     = false
}

variable "named_queries" {
  description = "Optional saved Athena SQL queries keyed by query name."
  type = map(object({
    database    = string
    description = optional(string, "")
    query       = string
  }))
  nullable = false
  default  = {}
}

variable "tags" {
  description = "Tags applied to the Athena workgroup."
  type        = map(string)
  nullable    = false
  default     = {}
}
