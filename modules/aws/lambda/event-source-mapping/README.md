# aws/lambda/event-source-mapping

Wires a streaming or queue event source (Kinesis Data Stream, DynamoDB Stream, SQS queue, or MSK)
to an existing AWS Lambda function with configurable batching, retry/bisect controls, optional
failure destination, and event filtering.

## Usage

```hcl
module "kinesis_trigger" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/lambda/event-source-mapping?ref=aws-lambda-event-source-mapping-v0.1.0"

  function_name                  = module.processor.function_name
  event_source_arn               = module.stream.arn
  starting_position              = "LATEST"
  batch_size                     = 25
  bisect_batch_on_function_error = true
  maximum_retry_attempts         = 3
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
| [aws_lambda_event_source_mapping.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_event_source_mapping) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_batch_size"></a> [batch\_size](#input\_batch\_size) | Maximum number of records Lambda reads from the event source per invocation. | `number` | `100` | no |
| <a name="input_bisect_batch_on_function_error"></a> [bisect\_batch\_on\_function\_error](#input\_bisect\_batch\_on\_function\_error) | Split a failing stream batch in two and retry. Stream sources only; leave null for SQS. | `bool` | `null` | no |
| <a name="input_destination_on_failure_arn"></a> [destination\_on\_failure\_arn](#input\_destination\_on\_failure\_arn) | Optional SQS queue or SNS topic ARN to receive discarded stream records after retries are exhausted. | `string` | `null` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Whether the event source mapping is active and polling records. | `bool` | `true` | no |
| <a name="input_event_source_arn"></a> [event\_source\_arn](#input\_event\_source\_arn) | ARN of the stream or queue event source (e.g. Kinesis data stream, DynamoDB stream, or SQS queue). | `string` | n/a | yes |
| <a name="input_filter_patterns"></a> [filter\_patterns](#input\_filter\_patterns) | Optional list of JSON filter criteria pattern strings evaluated before invoking Lambda. | `list(string)` | `[]` | no |
| <a name="input_function_name"></a> [function\_name](#input\_function\_name) | Name or ARN of the Lambda function to invoke when records arrive from the event source. | `string` | n/a | yes |
| <a name="input_function_response_types"></a> [function\_response\_types](#input\_function\_response\_types) | Optional response types supported by the function (e.g. ["ReportBatchItemFailures"]). | `list(string)` | `[]` | no |
| <a name="input_maximum_batching_window_in_seconds"></a> [maximum\_batching\_window\_in\_seconds](#input\_maximum\_batching\_window\_in\_seconds) | Maximum seconds to gather records before invoking the function (0-300). | `number` | `0` | no |
| <a name="input_maximum_retry_attempts"></a> [maximum\_retry\_attempts](#input\_maximum\_retry\_attempts) | Maximum retry attempts on function error (-1 for infinite, 0-10000). Stream sources only; leave null for SQS. | `number` | `null` | no |
| <a name="input_starting_position"></a> [starting\_position](#input\_starting\_position) | Position in the stream to start reading from (TRIM\_HORIZON, LATEST, or AT\_TIMESTAMP). Leave null for SQS event sources. | `string` | `"LATEST"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the event source mapping. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the Lambda event source mapping. |
| <a name="output_function_arn"></a> [function\_arn](#output\_function\_arn) | ARN of the target Lambda function. |
| <a name="output_id"></a> [id](#output\_id) | UUID of the Lambda event source mapping. |
| <a name="output_state"></a> [state](#output\_state) | Current state of the event source mapping (e.g. Enabled, Disabled). |
<!-- END_TF_DOCS -->
