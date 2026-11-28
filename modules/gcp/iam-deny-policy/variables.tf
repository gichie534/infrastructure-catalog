variable "attachment_point" {
  description = <<-EOT
    Resource the deny policy is attached to, in its full resource-name form, e.g.
    `cloudresourcemanager.googleapis.com/projects/my-project`,
    `cloudresourcemanager.googleapis.com/folders/123` or `cloudresourcemanager.googleapis.com/organizations/456`.
    The module URL-encodes it into the policy's `parent`.
  EOT
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^cloudresourcemanager\\.googleapis\\.com/(projects/[a-z][a-z0-9-]{4,28}[a-z0-9]|folders/[0-9]+|organizations/[0-9]+)$", var.attachment_point))
    error_message = "attachment_point must look like cloudresourcemanager.googleapis.com/projects/<PROJECT_ID> (or folders/<ID>, organizations/<ID>)."
  }
}

variable "name" {
  description = "Policy ID, unique per attachment point (lowercase letters, digits, hyphens; max 63)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,61}[a-z0-9]$", var.name))
    error_message = "name must start with a letter, use lowercase letters, digits and hyphens, and be at most 63 characters."
  }
}

variable "display_name" {
  description = "Human-readable policy name."
  type        = string
  nullable    = false
  default     = ""
}

variable "rules" {
  description = <<-EOT
    Deny rules, evaluated before any allow policy. Permissions use the `<service>.googleapis.com/<resource>.<verb>`
    form (e.g. `aiplatform.googleapis.com/reasoningEngines.update`), not the IAM `aiplatform.reasoningEngines.update`
    form. Principals use the v2 principal syntax (`principal://...`, `principalSet://...`).
      - `denial_condition` — optional CEL expression; the rule only applies when it evaluates to true.
  EOT
  type = list(object({
    description           = optional(string, "")
    denied_principals     = list(string)
    exception_principals  = optional(list(string), [])
    denied_permissions    = list(string)
    exception_permissions = optional(list(string), [])
    denial_condition = optional(object({
      title       = string
      expression  = string
      description = optional(string)
    }))
  }))
  nullable = false

  validation {
    condition     = length(var.rules) > 0
    error_message = "rules must contain at least one rule."
  }

  validation {
    condition = alltrue(flatten([
      for r in var.rules : [for p in r.denied_permissions : can(regex("^[a-z0-9.-]+\\.googleapis\\.com/.+$", p))]
    ]))
    error_message = "denied_permissions must use the v2 form <service>.googleapis.com/<resource>.<verb>."
  }

  validation {
    condition = alltrue(flatten([
      for r in var.rules : [for p in concat(r.denied_principals, r.exception_principals) : can(regex("^(principal|principalSet)://.+$", p))]
    ]))
    error_message = "denied_principals and exception_principals must use the v2 syntax principal://... or principalSet://..."
  }
}
