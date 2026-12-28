provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Unique name for the example Lex V2 bot."
  type        = string
  default     = "example-lex-bot"
}

module "lex_v2_bot" {
  source = "../../"

  name        = var.name
  description = "Example Amazon Lex V2 bot with Polly voice."
  locale_id   = "en_US"
  voice_id    = "Joanna"

  intents = {
    CheckStatus = {
      description       = "Check service status."
      sample_utterances = ["What is the service status", "Is everything operational"]
      enable_hook       = false
    }
  }

  tags = {
    Environment = "example"
  }
}

output "bot_id" {
  value = module.lex_v2_bot.bot_id
}

output "bot_name" {
  value = module.lex_v2_bot.bot_name
}
