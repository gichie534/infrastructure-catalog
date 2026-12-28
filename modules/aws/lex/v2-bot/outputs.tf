output "bot_id" {
  description = "Unique identifier of the Lex V2 bot."
  value       = aws_lexv2models_bot.this.id
}

output "bot_arn" {
  description = "ARN of the Lex V2 bot."
  value       = aws_lexv2models_bot.this.arn
}

output "bot_name" {
  description = "Name of the Lex V2 bot."
  value       = aws_lexv2models_bot.this.name
}

output "locale_id" {
  description = "Configured primary locale ID of the bot."
  value       = aws_lexv2models_bot_locale.this.locale_id
}

output "voice_id" {
  description = "Configured Amazon Polly voice ID."
  value       = var.voice_id
}

output "role_arn" {
  description = "ARN of the Lex V2 IAM service role."
  value       = aws_iam_role.bot.arn
}

output "intent_ids" {
  description = "Map of custom Lex V2 intent IDs keyed by intent name."
  value       = { for k, i in aws_lexv2models_intent.this : k => i.intent_id }
}
