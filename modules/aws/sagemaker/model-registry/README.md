# aws/sagemaker/model-registry

Provisions a SageMaker Model Package Group together with a scoped SageMaker execution IAM role
for training jobs, processing jobs, Pipelines, inference endpoints, and optional Feature Store
access.

## Usage

```hcl
module "sagemaker_registry" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/sagemaker/model-registry?ref=aws-sagemaker-model-registry-v0.1.0"

  name                        = "SentimentModels"
  description                 = "Versioned sentiment classifiers and complaint forecasters"
  s3_bucket_arns              = [module.data_lake.arn]
  enable_feature_store_access = true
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
| <a name="provider_aws"></a> [aws](#provider\_aws) | 6.75.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_iam_role.execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.additional_inline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.feature_store](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.sagemaker_core](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.sagemaker_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.additional](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_sagemaker_model_package_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sagemaker_model_package_group) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.feature_store](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sagemaker_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sagemaker_core](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sagemaker_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_partition.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/partition) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_inline_policies"></a> [additional\_inline\_policies](#input\_additional\_inline\_policies) | Optional extra least-privilege inline JSON policies embedded in the SageMaker execution role. | `map(string)` | `{}` | no |
| <a name="input_additional_policy_arns"></a> [additional\_policy\_arns](#input\_additional\_policy\_arns) | Optional extra managed policy ARNs attached to the SageMaker execution role. | `list(string)` | `[]` | no |
| <a name="input_description"></a> [description](#input\_description) | Human-readable description for the Model Package Group. | `string` | `""` | no |
| <a name="input_enable_feature_store_access"></a> [enable\_feature\_store\_access](#input\_enable\_feature\_store\_access) | Grant the SageMaker execution role permissions to ingest and query SageMaker Feature Store records. | `bool` | `false` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the SageMaker Model Package Group (1-63 alphanumeric or hyphen chars; also prefixes the execution role). | `string` | n/a | yes |
| <a name="input_s3_bucket_arns"></a> [s3\_bucket\_arns](#input\_s3\_bucket\_arns) | ARNs of S3 buckets the SageMaker execution role may read/write for training data, model artifacts, and offline feature storage. | `list(string)` | `[]` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Model Package Group and SageMaker execution role. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_execution_role_arn"></a> [execution\_role\_arn](#output\_execution\_role\_arn) | ARN of the SageMaker execution IAM role. |
| <a name="output_execution_role_name"></a> [execution\_role\_name](#output\_execution\_role\_name) | Name of the SageMaker execution IAM role. |
| <a name="output_model_package_group_arn"></a> [model\_package\_group\_arn](#output\_model\_package\_group\_arn) | ARN of the SageMaker Model Package Group. |
| <a name="output_model_package_group_name"></a> [model\_package\_group\_name](#output\_model\_package\_group\_name) | Name of the SageMaker Model Package Group. |
<!-- END_TF_DOCS -->
