# aws/config/compliance

Provisions a regional AWS Config configuration recorder, S3 delivery channel, IAM service role, and
a declarative map of AWS Managed Config Rules. Defaults to targeted resource recording
(`record_all_supported = false`) to keep lab recording costs minimal.

## Usage

```hcl
module "config_compliance" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/config/compliance?ref=aws-config-compliance-v0.1.0"

  name                 = "feedback-lab-config"
  delivery_bucket_name = module.data_lake.bucket
  delivery_bucket_arn  = module.data_lake.arn

  managed_rules = {
    s3-sse-enabled = {
      description       = "Checks that S3 buckets have default encryption enabled."
      source_identifier = "S3_BUCKET_SERVER_SIDE_ENCRYPTION_ENABLED"
      resource_types    = ["AWS::S3::Bucket"]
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
| [aws_config_config_rule.managed](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_config_rule) | resource |
| [aws_config_configuration_recorder.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_configuration_recorder) | resource |
| [aws_config_configuration_recorder_status.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_configuration_recorder_status) | resource |
| [aws_config_delivery_channel.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/config_delivery_channel) | resource |
| [aws_iam_role.config](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.config_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.config_managed](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_policy_document.config_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.config_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_delivery_bucket_arn"></a> [delivery\_bucket\_arn](#input\_delivery\_bucket\_arn) | ARN of the S3 delivery bucket (used to scope the Config service role's S3 permissions). | `string` | n/a | yes |
| <a name="input_delivery_bucket_name"></a> [delivery\_bucket\_name](#input\_delivery\_bucket\_name) | Name of the S3 bucket where AWS Config writes configuration snapshots and history. | `string` | n/a | yes |
| <a name="input_delivery_frequency"></a> [delivery\_frequency](#input\_delivery\_frequency) | Snapshot delivery frequency: One\_Hour, Three\_Hours, Six\_Hours, Twelve\_Hours, or TwentyFour\_Hours. | `string` | `"TwentyFour_Hours"` | no |
| <a name="input_delivery_prefix"></a> [delivery\_prefix](#input\_delivery\_prefix) | Optional S3 key prefix for AWS Config delivery objects. | `string` | `"aws-config"` | no |
| <a name="input_include_global_resource_types"></a> [include\_global\_resource\_types](#input\_include\_global\_resource\_types) | Include global IAM resources when `record_all_supported` is true. | `bool` | `false` | no |
| <a name="input_is_enabled"></a> [is\_enabled](#input\_is\_enabled) | Whether the configuration recorder is actively recording. | `bool` | `true` | no |
| <a name="input_managed_rules"></a> [managed\_rules](#input\_managed\_rules) | Map of AWS Managed Config Rules keyed by rule name. | <pre>map(object({<br/>    description       = optional(string, "")<br/>    source_identifier = string<br/>    resource_types    = optional(list(string), [])<br/>    input_parameters  = optional(string, null)<br/>  }))</pre> | `{}` | no |
| <a name="input_name"></a> [name](#input\_name) | Name applied to the AWS Config configuration recorder, delivery channel, and IAM service role. | `string` | n/a | yes |
| <a name="input_record_all_supported"></a> [record\_all\_supported](#input\_record\_all\_supported) | Record all supported AWS resource types. Set false and provide `resource_types` to limit recording cost to targeted services. | `bool` | `false` | no |
| <a name="input_resource_types"></a> [resource\_types](#input\_resource\_types) | Explicit AWS Config resource types to record when `record_all_supported` is false (e.g. AWS::S3::Bucket, AWS::Lambda::Function). | `list(string)` | <pre>[<br/>  "AWS::S3::Bucket",<br/>  "AWS::Lambda::Function"<br/>]</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to taggable resources created by this module (IAM role and Config rules). | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_recorder_id"></a> [recorder\_id](#output\_recorder\_id) | Name (ID) of the AWS Config configuration recorder. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the AWS Config IAM service role. |
| <a name="output_rule_arns"></a> [rule\_arns](#output\_rule\_arns) | Map of AWS Managed Config Rule ARNs keyed by rule name. |
<!-- END_TF_DOCS -->
