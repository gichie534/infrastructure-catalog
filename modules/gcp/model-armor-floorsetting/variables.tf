variable "parent" {
  description = "Scope of the floor setting: `projects/<PROJECT_ID>`, `folders/<ID>` or `organizations/<ID>`. Integrated services (Agent Platform, MCP) can only be enforced at project scope."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(projects/[a-z][a-z0-9-]{4,28}[a-z0-9]|folders/[0-9]+|organizations/[0-9]+)$", var.parent))
    error_message = "parent must be projects/<PROJECT_ID>, folders/<ID> or organizations/<ID>."
  }
}

variable "enforce" {
  description = "Enforce the floor setting. False keeps it defined but inactive."
  type        = bool
  nullable    = false
  default     = true
}

variable "ai_platform" {
  description = <<-EOT
    Screening of prompts and responses sent to Gemini models through Agent Platform (Vertex AI), or null to
    leave it off. `mode` is INSPECT_ONLY (log findings) or INSPECT_AND_BLOCK. Project scope only.
  EOT
  type = object({
    mode          = optional(string, "INSPECT_AND_BLOCK")
    cloud_logging = optional(bool, true)
  })
  nullable = true
  default  = {}

  validation {
    condition     = var.ai_platform == null || contains(["INSPECT_ONLY", "INSPECT_AND_BLOCK"], try(var.ai_platform.mode, ""))
    error_message = "ai_platform.mode must be INSPECT_ONLY or INSPECT_AND_BLOCK."
  }
}

variable "google_mcp_servers" {
  description = <<-EOT
    Screening of tool calls to and responses from Google-managed remote MCP servers (BigQuery, Cloud SQL, ...),
    or null to leave it off. Project scope only. Google advises against the prompt-injection filter for MCP
    traffic that carries no natural language, which is why INSPECT_ONLY is the default here.
  EOT
  type = object({
    mode          = optional(string, "INSPECT_ONLY")
    cloud_logging = optional(bool, true)
  })
  nullable = true
  default  = null

  validation {
    condition     = var.google_mcp_servers == null || contains(["INSPECT_ONLY", "INSPECT_AND_BLOCK"], try(var.google_mcp_servers.mode, ""))
    error_message = "google_mcp_servers.mode must be INSPECT_ONLY or INSPECT_AND_BLOCK."
  }
}

variable "prompt_injection" {
  description = "Prompt-injection and jailbreak detection, or null to disable. confidence_level: LOW_AND_ABOVE, MEDIUM_AND_ABOVE or HIGH."
  type = object({
    confidence_level = optional(string, "MEDIUM_AND_ABOVE")
  })
  nullable = true
  default  = {}

  validation {
    condition     = var.prompt_injection == null || contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], try(var.prompt_injection.confidence_level, ""))
    error_message = "prompt_injection.confidence_level must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE or HIGH."
  }
}

variable "malicious_uri_filter" {
  description = "Detect malicious URIs in prompts and responses."
  type        = bool
  nullable    = false
  default     = true
}

variable "rai_filters" {
  description = "Responsible-AI filters: filter type (SEXUALLY_EXPLICIT, HATE_SPEECH, HARASSMENT, DANGEROUS) => confidence level. Empty map disables RAI filtering."
  type        = map(string)
  nullable    = false
  default = {
    DANGEROUS         = "MEDIUM_AND_ABOVE"
    HARASSMENT        = "MEDIUM_AND_ABOVE"
    HATE_SPEECH       = "MEDIUM_AND_ABOVE"
    SEXUALLY_EXPLICIT = "MEDIUM_AND_ABOVE"
  }

  validation {
    condition     = alltrue([for k in keys(var.rai_filters) : contains(["SEXUALLY_EXPLICIT", "HATE_SPEECH", "HARASSMENT", "DANGEROUS"], k)])
    error_message = "rai_filters keys must be SEXUALLY_EXPLICIT, HATE_SPEECH, HARASSMENT or DANGEROUS."
  }

  validation {
    condition     = alltrue([for v in values(var.rai_filters) : contains(["LOW_AND_ABOVE", "MEDIUM_AND_ABOVE", "HIGH"], v)])
    error_message = "rai_filters values must be LOW_AND_ABOVE, MEDIUM_AND_ABOVE or HIGH."
  }
}

variable "sensitive_data_basic" {
  description = "Sensitive Data Protection basic detection (credit card numbers, government IDs, credentials, ...). It does not flag names or email addresses."
  type        = bool
  nullable    = false
  default     = true
}

variable "multi_language_detection" {
  description = "Run detections on non-English text as well."
  type        = bool
  nullable    = false
  default     = true
}
