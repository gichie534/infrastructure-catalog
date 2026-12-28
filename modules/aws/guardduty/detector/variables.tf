variable "enable" {
  description = "Enable the regional Amazon GuardDuty detector."
  type        = bool
  nullable    = false
  default     = true
}

variable "finding_publishing_frequency" {
  description = "Frequency of notifications sent for updated GuardDuty findings: FIFTEEN_MINUTES, ONE_HOUR, or SIX_HOURS."
  type        = string
  nullable    = false
  default     = "SIX_HOURS"

  validation {
    condition     = contains(["FIFTEEN_MINUTES", "ONE_HOUR", "SIX_HOURS"], var.finding_publishing_frequency)
    error_message = "finding_publishing_frequency must be FIFTEEN_MINUTES, ONE_HOUR, or SIX_HOURS."
  }
}

variable "enable_s3_logs" {
  description = "Enable GuardDuty S3 data event monitoring (S3_DATA_EVENTS feature) to detect anomalous bucket access."
  type        = bool
  nullable    = false
  default     = true
}

variable "tags" {
  description = "Tags applied to the GuardDuty detector."
  type        = map(string)
  nullable    = false
  default     = {}
}
