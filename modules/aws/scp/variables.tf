variable "name" {
  description = "Name of the Service Control Policy (1-128 characters, unique within the organization)."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 128
    error_message = "name must be 1-128 non-whitespace characters."
  }
}

variable "description" {
  description = "Human-readable explanation of what this Service Control Policy enforces (up to 512 characters)."
  type        = string
  nullable    = false
  default     = ""

  validation {
    condition     = length(var.description) <= 512
    error_message = "description must be at most 512 characters."
  }
}

variable "policy_json" {
  description = "IAM-formatted JSON policy document for the Service Control Policy (max 5,120 bytes excluding whitespace constraints enforced by AWS Organizations)."
  type        = string
  nullable    = false

  validation {
    condition     = can(jsondecode(var.policy_json))
    error_message = "policy_json must be valid JSON."
  }
}

variable "target_ids" {
  description = "Set of organization root IDs (`r-...`), Organizational Unit IDs (`ou-...`), or 12-digit AWS account IDs to attach this SCP to."
  type        = set(string)
  nullable    = false
  default     = []

  validation {
    condition     = alltrue([for id in var.target_ids : can(regex("^(r-[0-9a-z]{4,32}|ou-[0-9a-z]{4,32}-[a-z0-9]{8,32}|[0-9]{12})$", id))])
    error_message = "each entry in target_ids must be a root ID (r-...), OU ID (ou-...-...), or 12-digit AWS account ID."
  }
}

variable "skip_destroy" {
  description = "When true, destroying the Terraform resource leaves the SCP and its attachments intact in AWS Organizations (useful for break-glass guardrails)."
  type        = bool
  nullable    = false
  default     = false
}

variable "tags" {
  description = "Tags applied to the Service Control Policy."
  type        = map(string)
  nullable    = false
  default     = {}
}
