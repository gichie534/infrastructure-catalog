variable "name" {
  description = "Display name of the AWS member account (1-50 characters)."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 50
    error_message = "name must be 1-50 non-whitespace characters (AWS Organizations account name limit)."
  }
}

variable "email" {
  description = "Globally unique root email address for the AWS account (6-64 characters; `+` subaddressing such as `aws+audit@example.com` is supported)."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.email) >= 6 && length(var.email) <= 64 && can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.email))
    error_message = "email must be a valid email address between 6 and 64 characters."
  }
}

variable "parent_id" {
  description = "ID of the parent Organizational Unit (`ou-...`) or organization root (`r-...`) that owns this account."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(r-[0-9a-z]{4,32}|ou-[0-9a-z]{4,32}-[a-z0-9]{8,32})$", var.parent_id))
    error_message = "parent_id must be an AWS Organization root ID (r-...) or Organizational Unit ID (ou-...-...)."
  }
}

variable "role_name" {
  description = "Name of the IAM role AWS Organizations automatically bootstraps in the new account trusting the management account root."
  type        = string
  nullable    = false
  default     = "OrganizationAccountAccessRole"

  validation {
    condition     = can(regex("^[a-zA-Z0-9+=,.@_-]{1,64}$", var.role_name))
    error_message = "role_name must be a valid IAM role name (1-64 characters of [a-zA-Z0-9+=,.@_-])."
  }
}

variable "iam_user_access_to_billing" {
  description = "Whether IAM users and roles in the member account (when granted IAM billing permissions) can view billing data: ALLOW (default) or DENY."
  type        = string
  nullable    = false
  default     = "ALLOW"

  validation {
    condition     = contains(["ALLOW", "DENY"], var.iam_user_access_to_billing)
    error_message = "iam_user_access_to_billing must be ALLOW or DENY."
  }
}

variable "close_on_deletion" {
  description = <<-EOT
    Whether destroying the Terraform resource closes the AWS account (`true`) or removes it from state /
    organization management (`false`, default). Defaults to `false` because closed AWS accounts hold
    their email in a 90-day quarantine and count against AWS's rolling 30-day account-closure quota.
  EOT
  type        = bool
  nullable    = false
  default     = false
}

variable "tags" {
  description = "Tags applied to the AWS member account."
  type        = map(string)
  nullable    = false
  default     = {}
}
