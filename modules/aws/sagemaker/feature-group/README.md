# aws/sagemaker/feature-group

Provisions an Amazon SageMaker Feature Store group with declarative feature definitions, an S3
offline store (with automatic Glue Data Catalog registration), and an optional low-latency online
store.

## Usage

```hcl
module "feedback_features" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/sagemaker/feature-group?ref=aws-sagemaker-feature-group-v0.1.0"

  name                           = "feedback-features"
  role_arn                       = module.sagemaker_registry.execution_role_arn
  record_identifier_feature_name = "feedback_id"
  event_time_feature_name        = "event_time"
  offline_store_s3_uri           = "s3://${module.data_lake.bucket}/feature-store/"
  enable_online_store            = true

  features = [
    { name = "feedback_id", type = "String" },
    { name = "event_time", type = "String" },
    { name = "feedback_length_norm", type = "Fractional" },
    { name = "label", type = "Integral" },
  ]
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
| [aws_sagemaker_feature_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sagemaker_feature_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_description"></a> [description](#input\_description) | Human-readable description of the Feature Group. | `string` | `""` | no |
| <a name="input_disable_glue_table_creation"></a> [disable\_glue\_table\_creation](#input\_disable\_glue\_table\_creation) | When false (default), SageMaker automatically registers a Glue Data Catalog table for the offline store. | `bool` | `false` | no |
| <a name="input_enable_online_store"></a> [enable\_online\_store](#input\_enable\_online\_store) | Enable the low-latency online feature store alongside (or instead of) the offline store. | `bool` | `false` | no |
| <a name="input_event_time_feature_name"></a> [event\_time\_feature\_name](#input\_event\_time\_feature\_name) | Name of the feature recording the event timestamp (must appear in `features` as String or Fractional). | `string` | n/a | yes |
| <a name="input_features"></a> [features](#input\_features) | Ordered list of feature definitions (`type` must be Integral, Fractional, or String). | <pre>list(object({<br/>    name = string<br/>    type = string<br/>  }))</pre> | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Name of the SageMaker Feature Group (1-64 alphanumeric or hyphen chars). | `string` | n/a | yes |
| <a name="input_offline_store_kms_key_id"></a> [offline\_store\_kms\_key\_id](#input\_offline\_store\_kms\_key\_id) | Optional KMS key ID or ARN encrypting offline store Parquet files in S3. | `string` | `null` | no |
| <a name="input_offline_store_s3_uri"></a> [offline\_store\_s3\_uri](#input\_offline\_store\_s3\_uri) | S3 URI for the offline feature store (e.g. s3://my-bucket/feature-store/). Null disables the offline store. | `string` | `null` | no |
| <a name="input_record_identifier_feature_name"></a> [record\_identifier\_feature\_name](#input\_record\_identifier\_feature\_name) | Name of the feature that uniquely identifies each record (must appear in `features`). | `string` | n/a | yes |
| <a name="input_role_arn"></a> [role\_arn](#input\_role\_arn) | IAM role ARN assumed by SageMaker Feature Store to write to the S3 offline store and Glue Data Catalog. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the SageMaker Feature Group. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the SageMaker Feature Group. |
| <a name="output_name"></a> [name](#output\_name) | Name of the SageMaker Feature Group. |
| <a name="output_offline_store_s3_uri"></a> [offline\_store\_s3\_uri](#output\_offline\_store\_s3\_uri) | Configured S3 URI for the offline store, or null if disabled. |
<!-- END_TF_DOCS -->
