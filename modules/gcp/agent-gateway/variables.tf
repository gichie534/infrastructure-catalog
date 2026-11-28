variable "project_id" {
  description = "Project that hosts the gateway, its Agent Registry entries and the access policy."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6 to 30 characters, contain only lowercase letters, numbers, and hyphens, start with a letter, and not end with a hyphen."
  }
}

variable "region" {
  description = "Gateway region. Must match the region of the Agent Runtime agents bound to it."
  type        = string
  nullable    = false
}

variable "name" {
  description = "Gateway name (also used as a prefix for the authorization extension, policy and access policy)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,40}[a-z0-9]$", var.name))
    error_message = "name must start with a letter, use lowercase letters, digits and hyphens, and be at most 42 characters."
  }
}

variable "registry" {
  description = "Agent Registry the gateway checks destinations against. Null derives the regional registry of project_id/region."
  type        = string
  nullable    = true
  default     = null
}

variable "egress_principals" {
  description = <<-EOT
    Agent identities allowed to send traffic through the gateway to REGISTERED destinations, e.g. a single
    agent `principal://...` or every agent in a project `principalSet://.../attribute.platformContainer/aiplatform/projects/<n>`.
    Everything else is denied: an Agent-to-Anywhere gateway is default-deny.
  EOT
  type        = list(string)
  nullable    = false

  validation {
    condition     = length(var.egress_principals) > 0 && alltrue([for p in var.egress_principals : can(regex("^(principal|principalSet)://.+$", p))])
    error_message = "egress_principals must be a non-empty list of principal://... or principalSet://... strings."
  }
}

variable "endpoints" {
  description = <<-EOT
    Plain HTTP/gRPC destinations to register in Agent Registry, keyed by service ID (lowercase, hyphens).
    Hostname matching is exact — register every variant the agent's SDK resolves to (standard, regional, mTLS).
  EOT
  type = map(object({
    url              = string
    display_name     = optional(string)
    protocol_binding = optional(string, "HTTP_JSON")
  }))
  nullable = false
  default  = {}

  validation {
    condition     = alltrue([for e in values(var.endpoints) : contains(["JSONRPC", "GRPC", "HTTP_JSON"], e.protocol_binding)])
    error_message = "protocol_binding must be JSONRPC, GRPC or HTTP_JSON."
  }
}

variable "mcp_servers" {
  description = "Remote MCP servers to register in Agent Registry, keyed by service ID, e.g. `{ bigquery = { url = \"https://bigquery.googleapis.com/mcp\" } }`."
  type = map(object({
    url          = string
    display_name = optional(string)
  }))
  nullable = false
  default  = {}
}

variable "dry_run" {
  description = "Run the IAP authorization in DRY_RUN (audit-only) mode: denials are logged but traffic passes. Start here; flip to false once the logs are clean."
  type        = bool
  nullable    = false
  default     = true
}

variable "labels" {
  description = "Labels applied to the gateway and its authorization resources."
  type        = map(string)
  nullable    = false
  default     = {}
}
