variable "name" {
  description = "Name of the Amazon Lex V2 bot."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-zA-Z0-9_-]{1,100}$", var.name))
    error_message = "name must be 1-100 characters of alphanumerics, underscores, or hyphens."
  }
}

variable "description" {
  description = "Human-readable description for the Lex V2 bot."
  type        = string
  nullable    = false
  default     = ""
}

variable "locale_id" {
  description = "Primary Lex V2 bot locale (e.g. en_US)."
  type        = string
  nullable    = false
  default     = "en_US"
}

variable "voice_id" {
  description = "Amazon Polly voice ID attached to the bot locale (e.g. Joanna, Matthew, Danielle)."
  type        = string
  nullable    = false
  default     = "Joanna"
}

variable "voice_engine" {
  description = "Amazon Polly voice engine: neural, standard, long-form, or generative."
  type        = string
  nullable    = false
  default     = "neural"

  validation {
    condition     = contains(["neural", "standard", "long-form", "generative"], var.voice_engine)
    error_message = "voice_engine must be one of neural, standard, long-form, or generative."
  }
}

variable "nlu_confidence_threshold" {
  description = "Minimum NLU confidence threshold (0.0 to 1.0) required to match an intent."
  type        = number
  nullable    = false
  default     = 0.4

  validation {
    condition     = var.nlu_confidence_threshold >= 0 && var.nlu_confidence_threshold <= 1
    error_message = "nlu_confidence_threshold must be between 0.0 and 1.0."
  }
}

variable "idle_session_ttl_in_seconds" {
  description = "Idle session timeout in seconds (60-86400)."
  type        = number
  nullable    = false
  default     = 300

  validation {
    condition     = var.idle_session_ttl_in_seconds >= 60 && var.idle_session_ttl_in_seconds <= 86400
    error_message = "idle_session_ttl_in_seconds must be between 60 and 86400."
  }
}

variable "child_directed" {
  description = "Whether the bot is subject to COPPA (Children's Online Privacy Protection Act)."
  type        = bool
  nullable    = false
  default     = false
}

variable "fulfillment_lambda_name" {
  description = "Optional Lambda function name granted invoke permission from this Lex V2 bot."
  type        = string
  nullable    = true
  default     = null
}

variable "intents" {
  description = "Map of custom Lex V2 intents keyed by intent name, each with sample utterances and optional fulfillment hook toggle."
  type = map(object({
    description       = optional(string, "")
    sample_utterances = list(string)
    enable_hook       = optional(bool, true)
  }))
  nullable = false
  default  = {}
}

variable "tags" {
  description = "Tags applied to the Lex V2 bot and its IAM service role."
  type        = map(string)
  nullable    = false
  default     = {}
}
