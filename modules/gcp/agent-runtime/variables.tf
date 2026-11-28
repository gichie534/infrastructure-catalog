variable "project_id" {
  description = "Project to create the Agent Runtime instance in (aiplatform.googleapis.com must be enabled)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6 to 30 characters, contain only lowercase letters, numbers, and hyphens, start with a letter, and not end with a hyphen."
  }
}

variable "region" {
  description = "Agent Runtime region, e.g. us-central1. The agent identity principal and every revision live here."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]+-[a-z]+[0-9]$", var.region))
    error_message = "region must be a GCP region such as us-central1 (not a multi-region or `global`)."
  }
}

variable "display_name" {
  description = "Display name of the reasoning engine resource."
  type        = string
  nullable    = false

  validation {
    condition     = length(var.display_name) > 0 && length(var.display_name) <= 128
    error_message = "display_name must be 1-128 characters."
  }
}

variable "description" {
  description = "Free-text description shown in the console."
  type        = string
  nullable    = false
  default     = ""
}

variable "labels" {
  description = "Labels applied to the reasoning engine."
  type        = map(string)
  nullable    = false
  default     = {}
}

variable "memory_bank" {
  description = <<-EOT
    Memory Bank configuration. Null (default) keeps the platform defaults (Memory Bank stays available to the
    agent; nothing is customised here).
      - `default_ttl`              — e.g. "2592000s" (30 days); null keeps memories until deleted.
      - `disable_memory_revisions` — stop keeping a revision history per memory.
      - `managed_topics`           — subset of USER_PERSONAL_INFO, USER_PREFERENCES, KEY_CONVERSATION_DETAILS,
                                     EXPLICIT_INSTRUCTIONS that the platform should extract.
      - `custom_topics`            — map of label => description for domain-specific memories.
  EOT
  type = object({
    default_ttl              = optional(string)
    disable_memory_revisions = optional(bool, false)
    managed_topics           = optional(list(string), [])
    custom_topics            = optional(map(string), {})
  })
  nullable = true
  default  = null

  validation {
    condition = var.memory_bank == null || alltrue([
      for t in try(var.memory_bank.managed_topics, []) :
      contains(["USER_PERSONAL_INFO", "USER_PREFERENCES", "KEY_CONVERSATION_DETAILS", "EXPLICIT_INSTRUCTIONS"], t)
    ])
    error_message = "managed_topics entries must be USER_PERSONAL_INFO, USER_PREFERENCES, KEY_CONVERSATION_DETAILS or EXPLICIT_INSTRUCTIONS."
  }

  validation {
    condition     = var.memory_bank == null || try(var.memory_bank.default_ttl, null) == null || can(regex("^[0-9]+s$", var.memory_bank.default_ttl))
    error_message = "memory_bank.default_ttl must be a duration in seconds, e.g. \"2592000s\"."
  }
}

variable "invoker_members" {
  description = <<-EOT
    Principals allowed to call the agent, as a map of stable label => IAM member string
    (e.g. `{ slack_worker = "serviceAccount:worker@p.iam.gserviceaccount.com" }`). Granted `invoker_role` on
    THIS reasoning engine only — never project-wide, which would also let them query or modify other agents.
  EOT
  type        = map(string)
  nullable    = false
  default     = {}

  validation {
    condition     = alltrue([for m in values(var.invoker_members) : can(regex("^(serviceAccount|user|group|domain|principal|principalSet):.+$", m))])
    error_message = "invoker_members values must be IAM member strings such as serviceAccount:<email>."
  }
}

variable "invoker_role" {
  description = "Role granted to invoker_members on the reasoning engine. roles/aiplatform.user covers query, streamQuery and the session class methods."
  type        = string
  nullable    = false
  default     = "roles/aiplatform.user"
}

variable "force_destroy" {
  description = "Delete the engine even while it still has sessions, memories or revisions (deletion_policy = FORCE). Without it, destroy fails once the agent has been used."
  type        = bool
  nullable    = false
  default     = false
}
