variable "name" {
  description = "Name of the Organizational Unit (1-128 characters, unique among sibling OUs under the same parent)."
  type        = string
  nullable    = false

  validation {
    condition     = length(trimspace(var.name)) >= 1 && length(var.name) <= 128
    error_message = "name must be 1-128 non-whitespace characters."
  }
}

variable "parent_id" {
  description = "ID of the parent organization root (`r-...`) or parent Organizational Unit (`ou-...`)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(r-[0-9a-z]{4,32}|ou-[0-9a-z]{4,32}-[a-z0-9]{8,32})$", var.parent_id))
    error_message = "parent_id must be an AWS Organization root ID (r-...) or Organizational Unit ID (ou-...-...)."
  }
}

variable "tags" {
  description = "Tags applied to the Organizational Unit."
  type        = map(string)
  nullable    = false
  default     = {}
}
