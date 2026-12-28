variable "name" {
  description = "Name of the SageMaker Model Package Group (1-63 alphanumeric or hyphen chars; also prefixes the execution role)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9](-*[a-zA-Z0-9]){0,62}$", var.name))
    error_message = "name must be 1-63 alphanumeric characters or hyphens, starting and ending with an alphanumeric character."
  }
}

variable "description" {
  description = "Human-readable description for the Model Package Group."
  type        = string
  nullable    = false
  default     = ""
}

variable "s3_bucket_arns" {
  description = "ARNs of S3 buckets the SageMaker execution role may read/write for training data, model artifacts, and offline feature storage."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "enable_feature_store_access" {
  description = "Grant the SageMaker execution role permissions to ingest and query SageMaker Feature Store records."
  type        = bool
  nullable    = false
  default     = false
}

variable "additional_policy_arns" {
  description = "Optional extra managed policy ARNs attached to the SageMaker execution role."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "additional_inline_policies" {
  description = "Optional extra least-privilege inline JSON policies embedded in the SageMaker execution role."
  type        = map(string)
  nullable    = false
  default     = {}
}

variable "tags" {
  description = "Tags applied to the Model Package Group and SageMaker execution role."
  type        = map(string)
  nullable    = false
  default     = {}
}
