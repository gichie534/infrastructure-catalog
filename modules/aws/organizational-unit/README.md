# aws/organizational-unit

A single **AWS Organizations Organizational Unit (OU)** — the AWS counterpart to `gcp/folder`.

Accepts either the organization root ID (`r-...`) or another OU ID (`ou-...`) as `parent_id`, so both
top-level and nested OUs use the exact same module in a directory-as-hierarchy layout.

## Usage

```hcl
module "labs_ou" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/organizational-unit?ref=aws-organizational-unit-v0.1.0"

  name      = "labs"
  parent_id = module.organization.root_id

  tags = {
    ManagedBy = "terragrunt"
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.3 |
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
| [aws_organizations_organizational_unit.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organizational_unit) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_name"></a> [name](#input\_name) | Name of the Organizational Unit (1-128 characters, unique among sibling OUs under the same parent). | `string` | n/a | yes |
| <a name="input_parent_id"></a> [parent\_id](#input\_parent\_id) | ID of the parent organization root (`r-...`) or parent Organizational Unit (`ou-...`). | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Organizational Unit. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the Organizational Unit. |
| <a name="output_id"></a> [id](#output\_id) | ID of the Organizational Unit (`ou-...`). Pass as `parent_id` to child OUs or member accounts, or in `target_ids` on `aws/scp`. |
| <a name="output_name"></a> [name](#output\_name) | Name of the Organizational Unit. |
<!-- END_TF_DOCS -->
