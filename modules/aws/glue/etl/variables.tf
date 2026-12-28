variable "database_name" {
  description = "Name of the AWS Glue Data Catalog database (lowercase letters, digits, underscores)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z0-9_]{1,255}$", var.database_name))
    error_message = "database_name must be 1-255 lowercase alphanumeric characters or underscores."
  }
}

variable "database_description" {
  description = "Optional human-readable description for the Glue Data Catalog database."
  type        = string
  nullable    = false
  default     = ""
}

variable "tables" {
  description = "Declarative Glue Data Catalog external tables keyed by table name."
  type = map(object({
    description           = optional(string, "")
    table_type            = optional(string, "EXTERNAL_TABLE")
    location              = string
    input_format          = optional(string, "org.apache.hadoop.mapred.TextInputFormat")
    output_format         = optional(string, "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat")
    serialization_library = optional(string, "org.openx.data.jsonserde.JsonSerDe")
    serde_parameters      = optional(map(string), {})
    parameters            = optional(map(string), { "classification" = "json" })
    columns = list(object({
      name    = string
      type    = string
      comment = optional(string, "")
    }))
  }))
  nullable = false
  default  = {}
}

variable "job" {
  description = <<-EOT
    Optional AWS Glue ETL job configuration (null skips creating a job and execution role).
    Supports both lightweight `pythonshell` jobs (set `max_capacity`, e.g. 0.0625 or 1.0) and
    Spark `glueetl` jobs (set `worker_type` and `number_of_workers`).
  EOT
  type = object({
    name              = string
    description       = optional(string, "")
    script_location   = string
    command_name      = optional(string, "pythonshell")
    python_version    = optional(string, "3.9")
    glue_version      = optional(string, "3.0")
    max_capacity      = optional(number, 0.0625)
    worker_type       = optional(string, null)
    number_of_workers = optional(number, null)
    timeout           = optional(number, 15)
    max_retries       = optional(number, 0)
    default_arguments = optional(map(string), {})
  })
  nullable = true
  default  = null

  validation {
    condition     = var.job == null || contains(["pythonshell", "glueetl", "gluestreaming"], var.job.command_name)
    error_message = "job.command_name must be one of pythonshell, glueetl, or gluestreaming."
  }
}

variable "s3_bucket_arns" {
  description = "ARNs of S3 buckets the Glue job execution role may read from and write to."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "additional_inline_policies" {
  description = "Optional extra least-privilege inline JSON policies attached to the Glue job role (e.g. SageMaker Feature Store PutRecord)."
  type        = map(string)
  nullable    = false
  default     = {}
}

variable "tags" {
  description = "Tags applied to every taggable resource created by this module."
  type        = map(string)
  nullable    = false
  default     = {}
}
