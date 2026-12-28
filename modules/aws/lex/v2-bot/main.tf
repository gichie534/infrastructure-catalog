# Amazon Lex V2 conversational bot with an Amazon Polly voice locale, declarative custom intents,
# a dedicated Lex V2 IAM service role, and optional Lambda fulfillment invoke permission.

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

data "aws_iam_policy_document" "lex_assume" {
  statement {
    sid     = "AllowLexV2AssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lexv2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "bot" {
  name               = "${var.name}-lexv2-role"
  assume_role_policy = data.aws_iam_policy_document.lex_assume.json
  tags               = var.tags
}

data "aws_iam_policy_document" "lex_runtime" {
  statement {
    sid = "AllowPollySynthesis"
    actions = [
      "polly:SynthesizeSpeech",
    ]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "lex_runtime" {
  name   = "polly-synthesis"
  role   = aws_iam_role.bot.id
  policy = data.aws_iam_policy_document.lex_runtime.json
}

resource "aws_lexv2models_bot" "this" {
  name                        = var.name
  description                 = var.description
  role_arn                    = aws_iam_role.bot.arn
  idle_session_ttl_in_seconds = var.idle_session_ttl_in_seconds

  data_privacy {
    child_directed = var.child_directed
  }

  tags = var.tags
}

resource "aws_lexv2models_bot_locale" "this" {
  bot_id                           = aws_lexv2models_bot.this.id
  bot_version                      = "DRAFT"
  locale_id                        = var.locale_id
  n_lu_intent_confidence_threshold = var.nlu_confidence_threshold

  voice_settings {
    voice_id = var.voice_id
    engine   = var.voice_engine
  }
}

resource "aws_lexv2models_intent" "this" {
  for_each = var.intents

  bot_id      = aws_lexv2models_bot.this.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.this.locale_id
  name        = each.key
  description = each.value.description

  dynamic "sample_utterance" {
    for_each = each.value.sample_utterances
    content {
      utterance = sample_utterance.value
    }
  }

  fulfillment_code_hook {
    enabled = each.value.enable_hook
  }
}

resource "aws_lambda_permission" "allow_lex" {
  count = var.fulfillment_lambda_name != null ? 1 : 0

  statement_id  = "AllowLexV2Invoke-${replace(var.name, "/[^a-zA-Z0-9-_]/", "-")}"
  action        = "lambda:InvokeFunction"
  function_name = var.fulfillment_lambda_name
  principal     = "lexv2.amazonaws.com"
  source_arn    = "arn:${data.aws_partition.current.partition}:lex:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:bot-alias/${aws_lexv2models_bot.this.id}/*"
}
