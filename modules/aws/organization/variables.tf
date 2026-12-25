variable "feature_set" {
  description = "Feature set of the AWS Organization: ALL (default, required for SCPs and delegated administrators) or CONSOLIDATED_BILLING."
  type        = string
  nullable    = false
  default     = "ALL"

  validation {
    condition     = contains(["ALL", "CONSOLIDATED_BILLING"], var.feature_set)
    error_message = "feature_set must be ALL or CONSOLIDATED_BILLING."
  }
}

variable "aws_service_access_principals" {
  description = <<-EOT
    AWS service principals granted trusted access across the organization (for example
    `sso.amazonaws.com`, `config.amazonaws.com`, `config-multiaccountsetup.amazonaws.com`,
    `cloudtrail.amazonaws.com`, `ram.amazonaws.com`). Enabling trusted access is free and is a
    prerequisite before registering a member account as a delegated administrator for that service.
  EOT
  type        = set(string)
  nullable    = false
  default     = []

  validation {
    condition     = alltrue([for p in var.aws_service_access_principals : can(regex("^[a-z0-9.-]+\\.amazonaws\\.com$", p))])
    error_message = "each entry in aws_service_access_principals must be an *.amazonaws.com service principal."
  }
}

variable "enabled_policy_types" {
  description = <<-EOT
    Organization policy types enabled on the organization root. Defaults to `["SERVICE_CONTROL_POLICY"]`
    so guardrail SCPs can be attached to OUs and member accounts immediately. Requires `feature_set = "ALL"`.
  EOT
  type        = set(string)
  nullable    = false
  default     = ["SERVICE_CONTROL_POLICY"]

  validation {
    condition = alltrue([
      for t in var.enabled_policy_types : contains([
        "SERVICE_CONTROL_POLICY",
        "TAG_POLICY",
        "BACKUP_POLICY",
        "AISERVICES_OPT_OUT_POLICY",
        "RESOURCE_CONTROL_POLICY",
        "DECLARATIVE_POLICY_EC2",
        "CHATBOT_POLICY",
      ], t)
    ])
    error_message = "enabled_policy_types entries must be valid AWS Organizations policy types."
  }
}
