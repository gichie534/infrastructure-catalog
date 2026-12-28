# aws/lex/v2-bot

Provisions an Amazon Lex V2 conversational bot with an Amazon Polly voice locale, declarative
custom intents, a dedicated IAM service role, and optional Lambda fulfillment invoke permission.

## Usage

```hcl
module "assistant_bot" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/lex/v2-bot?ref=aws-lex-v2-bot-v0.1.0"

  name                    = "SentilyticsAssistant"
  locale_id               = "en_US"
  voice_id                = "Joanna"
  fulfillment_lambda_name = module.lex_fulfillment.function_name

  intents = {
    CheckServiceStatus = {
      description       = "Query recent customer sentiment and service health."
      sample_utterances = ["What is the service status", "How is shipping performing"]
    }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_role.bot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.lex_runtime](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_lambda_permission.allow_lex](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |
| [aws_lexv2models_bot.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lexv2models_bot) | resource |
| [aws_lexv2models_bot_locale.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lexv2models_bot_locale) | resource |
| [aws_lexv2models_intent.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lexv2models_intent) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.lex_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.lex_runtime](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_child_directed"></a> [child\_directed](#input\_child\_directed) | Whether the bot is subject to COPPA (Children's Online Privacy Protection Act). | `bool` | `false` | no |
| <a name="input_description"></a> [description](#input\_description) | Human-readable description for the Lex V2 bot. | `string` | `""` | no |
| <a name="input_fulfillment_lambda_name"></a> [fulfillment\_lambda\_name](#input\_fulfillment\_lambda\_name) | Optional Lambda function name granted invoke permission from this Lex V2 bot. | `string` | `null` | no |
| <a name="input_idle_session_ttl_in_seconds"></a> [idle\_session\_ttl\_in\_seconds](#input\_idle\_session\_ttl\_in\_seconds) | Idle session timeout in seconds (60-86400). | `number` | `300` | no |
| <a name="input_intents"></a> [intents](#input\_intents) | Map of custom Lex V2 intents keyed by intent name, each with sample utterances and optional fulfillment hook toggle. | <pre>map(object({<br/>    description       = optional(string, "")<br/>    sample_utterances = list(string)<br/>    enable_hook       = optional(bool, true)<br/>  }))</pre> | `{}` | no |
| <a name="input_locale_id"></a> [locale\_id](#input\_locale\_id) | Primary Lex V2 bot locale (e.g. en\_US). | `string` | `"en_US"` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the Amazon Lex V2 bot. | `string` | n/a | yes |
| <a name="input_nlu_confidence_threshold"></a> [nlu\_confidence\_threshold](#input\_nlu\_confidence\_threshold) | Minimum NLU confidence threshold (0.0 to 1.0) required to match an intent. | `number` | `0.4` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Lex V2 bot and its IAM service role. | `map(string)` | `{}` | no |
| <a name="input_voice_engine"></a> [voice\_engine](#input\_voice\_engine) | Amazon Polly voice engine: neural, standard, long-form, or generative. | `string` | `"neural"` | no |
| <a name="input_voice_id"></a> [voice\_id](#input\_voice\_id) | Amazon Polly voice ID attached to the bot locale (e.g. Joanna, Matthew, Danielle). | `string` | `"Joanna"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bot_arn"></a> [bot\_arn](#output\_bot\_arn) | ARN of the Lex V2 bot. |
| <a name="output_bot_id"></a> [bot\_id](#output\_bot\_id) | Unique identifier of the Lex V2 bot. |
| <a name="output_bot_name"></a> [bot\_name](#output\_bot\_name) | Name of the Lex V2 bot. |
| <a name="output_intent_ids"></a> [intent\_ids](#output\_intent\_ids) | Map of custom Lex V2 intent IDs keyed by intent name. |
| <a name="output_locale_id"></a> [locale\_id](#output\_locale\_id) | Configured primary locale ID of the bot. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the Lex V2 IAM service role. |
| <a name="output_voice_id"></a> [voice\_id](#output\_voice\_id) | Configured Amazon Polly voice ID. |
<!-- END_TF_DOCS -->
