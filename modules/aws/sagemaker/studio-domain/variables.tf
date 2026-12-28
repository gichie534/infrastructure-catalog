variable "name" {
  description = "Name of the Amazon SageMaker Studio Domain (1-63 alphanumeric or hyphen chars)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9](-*[a-zA-Z0-9]){0,62}$", var.name))
    error_message = "name must be 1-63 alphanumeric characters or hyphens, starting and ending with an alphanumeric character."
  }
}

variable "vpc_id" {
  description = "ID of the VPC the SageMaker Studio Domain attaches to."
  type        = string
  nullable    = false
}

variable "subnet_ids" {
  description = "List of subnet IDs in `vpc_id` used by SageMaker Studio Domain apps."
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.subnet_ids) >= 1
    error_message = "at least one subnet ID must be provided."
  }
}

variable "auth_mode" {
  description = "Authentication mode for the domain: IAM (default) or SSO."
  type        = string
  nullable    = false
  default     = "IAM"

  validation {
    condition     = contains(["IAM", "SSO"], var.auth_mode)
    error_message = "auth_mode must be IAM or SSO."
  }
}

variable "app_network_access_type" {
  description = "Network access mode for Studio apps: PublicInternetOnly (default, no NAT gateway needed) or VpcOnly."
  type        = string
  nullable    = false
  default     = "PublicInternetOnly"

  validation {
    condition     = contains(["PublicInternetOnly", "VpcOnly"], var.app_network_access_type)
    error_message = "app_network_access_type must be PublicInternetOnly or VpcOnly."
  }
}

variable "home_efs_retention_policy" {
  description = "What happens to the Studio home EFS volume when the domain is deleted: Delete (clean lab teardown) or Retain."
  type        = string
  nullable    = false
  default     = "Delete"

  validation {
    condition     = contains(["Delete", "Retain"], var.home_efs_retention_policy)
    error_message = "home_efs_retention_policy must be Delete or Retain."
  }
}

variable "user_profiles" {
  description = "List of SageMaker Studio user profile names to create inside the domain."
  type        = list(string)
  nullable    = false
  default     = ["analyst"]

  validation {
    condition     = length(var.user_profiles) >= 1
    error_message = "at least one user profile name must be provided."
  }
}

variable "s3_bucket_arns" {
  description = "ARNs of S3 buckets the Studio execution role may read from and write to."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "additional_policy_arns" {
  description = "Optional extra managed IAM policy ARNs attached to the Studio execution role."
  type        = list(string)
  nullable    = false
  default     = []
}

variable "tags" {
  description = "Tags applied to the Studio domain, user profiles, and IAM execution role."
  type        = map(string)
  nullable    = false
  default     = {}
}
