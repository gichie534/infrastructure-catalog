# aws/athena/workgroup

Provisions an Amazon Athena workgroup with enforced S3 result encryption (`SSE_S3` by default), a
configurable `bytes_scanned_cutoff_per_query` FinOps guardrail, CloudWatch metrics, and optional
saved named queries.

## Usage

```hcl
module "analytics_athena" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/athena/workgroup?ref=aws-athena-workgroup-v0.1.0"

  name            = "feedback-analytics"
  output_location = "s3://${module.data_lake.bucket}/athena-results/"
  force_destroy   = true

  named_queries = {
    sentiment_breakdown = {
      database = module.analytics_glue.database_name
      query    = "SELECT sentiment, COUNT(*) AS cnt FROM processed_feedback GROUP BY sentiment;"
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
| [aws_athena_named_query.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/athena_named_query) | resource |
| [aws_athena_workgroup.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/athena_workgroup) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bytes_scanned_cutoff_per_query"></a> [bytes\_scanned\_cutoff\_per\_query](#input\_bytes\_scanned\_cutoff\_per\_query) | Per-query data scan cap in bytes (FinOps guardrail; minimum 10485760 = 10 MiB). Default 1 GiB. | `number` | `1073741824` | no |
| <a name="input_description"></a> [description](#input\_description) | Optional human-readable description for the workgroup. | `string` | `""` | no |
| <a name="input_encryption_option"></a> [encryption\_option](#input\_encryption\_option) | Encryption for Athena query results in S3: SSE\_S3 (default), SSE\_KMS, or CSE\_KMS. | `string` | `"SSE_S3"` | no |
| <a name="input_enforce_workgroup_configuration"></a> [enforce\_workgroup\_configuration](#input\_enforce\_workgroup\_configuration) | Force all queries in this workgroup to use its output location, encryption, and scan cap. | `bool` | `true` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Allow Terraform/OpenTofu to delete the workgroup even when it contains saved named queries. | `bool` | `false` | no |
| <a name="input_kms_key_arn"></a> [kms\_key\_arn](#input\_kms\_key\_arn) | KMS key ARN used when encryption\_option is SSE\_KMS or CSE\_KMS. Leave null for SSE\_S3. | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the Amazon Athena workgroup. | `string` | n/a | yes |
| <a name="input_named_queries"></a> [named\_queries](#input\_named\_queries) | Optional saved Athena SQL queries keyed by query name. | <pre>map(object({<br/>    database    = string<br/>    description = optional(string, "")<br/>    query       = string<br/>  }))</pre> | `{}` | no |
| <a name="input_output_location"></a> [output\_location](#input\_output\_location) | S3 URI where Athena writes query result files (e.g. s3://my-bucket/athena-results/). | `string` | n/a | yes |
| <a name="input_publish_cloudwatch_metrics_enabled"></a> [publish\_cloudwatch\_metrics\_enabled](#input\_publish\_cloudwatch\_metrics\_enabled) | Publish query execution metrics to Amazon CloudWatch. | `bool` | `true` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Athena workgroup. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the Athena workgroup. |
| <a name="output_name"></a> [name](#output\_name) | Name of the Athena workgroup. |
| <a name="output_named_query_ids"></a> [named\_query\_ids](#output\_named\_query\_ids) | Map of saved Athena named query IDs keyed by query name. |
<!-- END_TF_DOCS -->
