# aws/sagemaker/studio-domain

Provisions an Amazon SageMaker Studio Domain (modern Studio web portal, `$0` idle when no compute
spaces are running), a scoped IAM execution role, and one or more user profiles so you can visually
browse Feature Store, Model Registry, Pipelines, and Endpoints in SageMaker Studio.

## Usage

```hcl
module "sagemaker_studio" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/sagemaker/studio-domain?ref=aws-sagemaker-studio-domain-v0.1.0"

  name           = "smart-feedback-studio"
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.public_subnet_ids
  user_profiles  = ["analyst"]
  s3_bucket_arns = [module.data_lake.arn]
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
| [aws_iam_role.studio](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.studio_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.additional](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachment.sagemaker_full](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_sagemaker_domain.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sagemaker_domain) | resource |
| [aws_sagemaker_user_profile.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sagemaker_user_profile) | resource |
| [aws_iam_policy_document.sagemaker_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.studio_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_policy_arns"></a> [additional\_policy\_arns](#input\_additional\_policy\_arns) | Optional extra managed IAM policy ARNs attached to the Studio execution role. | `list(string)` | `[]` | no |
| <a name="input_app_network_access_type"></a> [app\_network\_access\_type](#input\_app\_network\_access\_type) | Network access mode for Studio apps: PublicInternetOnly (default, no NAT gateway needed) or VpcOnly. | `string` | `"PublicInternetOnly"` | no |
| <a name="input_auth_mode"></a> [auth\_mode](#input\_auth\_mode) | Authentication mode for the domain: IAM (default) or SSO. | `string` | `"IAM"` | no |
| <a name="input_home_efs_retention_policy"></a> [home\_efs\_retention\_policy](#input\_home\_efs\_retention\_policy) | What happens to the Studio home EFS volume when the domain is deleted: Delete (clean lab teardown) or Retain. | `string` | `"Delete"` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the Amazon SageMaker Studio Domain (1-63 alphanumeric or hyphen chars). | `string` | n/a | yes |
| <a name="input_s3_bucket_arns"></a> [s3\_bucket\_arns](#input\_s3\_bucket\_arns) | ARNs of S3 buckets the Studio execution role may read from and write to. | `list(string)` | `[]` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | List of subnet IDs in `vpc_id` used by SageMaker Studio Domain apps. | `list(string)` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Studio domain, user profiles, and IAM execution role. | `map(string)` | `{}` | no |
| <a name="input_user_profiles"></a> [user\_profiles](#input\_user\_profiles) | List of SageMaker Studio user profile names to create inside the domain. | `list(string)` | <pre>[<br/>  "analyst"<br/>]</pre> | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | ID of the VPC the SageMaker Studio Domain attaches to. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_domain_arn"></a> [domain\_arn](#output\_domain\_arn) | ARN of the SageMaker Studio Domain. |
| <a name="output_domain_id"></a> [domain\_id](#output\_domain\_id) | Unique identifier of the SageMaker Studio Domain. |
| <a name="output_domain_url"></a> [domain\_url](#output\_domain\_url) | Web URL of the SageMaker Studio Domain. |
| <a name="output_execution_role_arn"></a> [execution\_role\_arn](#output\_execution\_role\_arn) | ARN of the SageMaker Studio IAM execution role. |
| <a name="output_home_efs_file_system_id"></a> [home\_efs\_file\_system\_id](#output\_home\_efs\_file\_system\_id) | ID of the managed EFS file system created for the Studio Domain. |
| <a name="output_user_profile_names"></a> [user\_profile\_names](#output\_user\_profile\_names) | Sorted list of Studio user profile names created in this domain. |
<!-- END_TF_DOCS -->
