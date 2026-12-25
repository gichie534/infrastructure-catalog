# aws/organization-account

Provisions a single **AWS Organizations member account** (`aws_organizations_account`) inside a target
Organizational Unit or root — the AWS counterpart to `gcp/project`.

## Things worth knowing

- **AWS accounts are persistent, not ephemeral.** Unlike GCP projects, every AWS account requires a
  globally unique email address (`aws+sandbox@example.com` works cleanly). Closing an account puts that
  email in a 90-day post-closure quarantine and consumes AWS's rolling 30-day account-closure quota
  (~10% of member accounts, minimum 10). Keep accounts in bootstrap infrastructure and deploy/destroy
  *workloads* inside them.
- **`close_on_deletion` defaults to `false`** so an accidental `destroy` does not burn an email address
  or closure slot. Set `close_on_deletion = true` deliberately when retiring an account.
- **Re-parenting is non-destructive.** Changing `parent_id` moves the existing account to the new OU in
  place.

## Usage

```hcl
module "sandbox_account" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/organization-account?ref=aws-organization-account-v0.1.0"

  name      = "sandbox"
  email     = "aws+sandbox@example.com"
  parent_id = module.labs_ou.id

  tags = {
    Purpose   = "labs-sandbox"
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
| [aws_organizations_account.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_account) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_close_on_deletion"></a> [close\_on\_deletion](#input\_close\_on\_deletion) | Whether destroying the Terraform resource closes the AWS account (`true`) or removes it from state /<br/>organization management (`false`, default). Defaults to `false` because closed AWS accounts hold<br/>their email in a 90-day quarantine and count against AWS's rolling 30-day account-closure quota. | `bool` | `false` | no |
| <a name="input_email"></a> [email](#input\_email) | Globally unique root email address for the AWS account (6-64 characters; `+` subaddressing such as `aws+audit@example.com` is supported). | `string` | n/a | yes |
| <a name="input_iam_user_access_to_billing"></a> [iam\_user\_access\_to\_billing](#input\_iam\_user\_access\_to\_billing) | Whether IAM users and roles in the member account (when granted IAM billing permissions) can view billing data: ALLOW (default) or DENY. | `string` | `"ALLOW"` | no |
| <a name="input_name"></a> [name](#input\_name) | Display name of the AWS member account (1-50 characters). | `string` | n/a | yes |
| <a name="input_parent_id"></a> [parent\_id](#input\_parent\_id) | ID of the parent Organizational Unit (`ou-...`) or organization root (`r-...`) that owns this account. | `string` | n/a | yes |
| <a name="input_role_name"></a> [role\_name](#input\_role\_name) | Name of the IAM role AWS Organizations automatically bootstraps in the new account trusting the management account root. | `string` | `"OrganizationAccountAccessRole"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the AWS member account. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the member account. |
| <a name="output_email"></a> [email](#output\_email) | Root email address of the member account. |
| <a name="output_id"></a> [id](#output\_id) | 12-digit AWS account ID of the created member account. |
| <a name="output_management_access_role_arn"></a> [management\_access\_role\_arn](#output\_management\_access\_role\_arn) | ARN of the management-trusted IAM role AWS Organizations bootstrapped in the member account (`arn:aws:iam::<id>:role/<role_name>`). |
| <a name="output_name"></a> [name](#output\_name) | Display name of the member account. |
<!-- END_TF_DOCS -->
