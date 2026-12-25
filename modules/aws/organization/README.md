# aws/organization

Provisions the root **AWS Organization** (`aws_organizations_organization`), enables governance policy
types on the root, and configures trusted AWS service principals for multi-account integrations (IAM
Identity Center, AWS Config, CloudTrail, RAM, StackSets).

Kept atomic on purpose: organizational units (`aws/organizational-unit`), member accounts
(`aws/organization-account`), and service control policies (`aws/scp`) are separate modules so an
organization can be modeled as a directory-as-hierarchy tree where each node owns its own state and
blast radius.

## Things worth knowing

- **`feature_set = "ALL"` is one-way.** Moving from `CONSOLIDATED_BILLING` to `ALL` is supported,
  whereas downgrading back requires recreating the organization. Leave it at `"ALL"` whenever you want
  SCPs or delegated administrators.
- **Trusted service access is free.** Adding `config.amazonaws.com` or `cloudtrail.amazonaws.com` to
  `aws_service_access_principals` only authorizes the service to read organization metadata and accept
  delegated administrators; it creates no trails or recorders of its own.
- **Management account immunity.** Service Control Policies enabled here **never** restrict principals
  inside the management account itself — run workloads in member accounts so your guardrails actually
  apply.

## Usage

```hcl
module "organization" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/organization?ref=aws-organization-v0.1.0"

  feature_set          = "ALL"
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]

  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
    "config-multiaccountsetup.amazonaws.com",
    "config.amazonaws.com",
    "ram.amazonaws.com",
    "sso.amazonaws.com",
  ]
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
| [aws_organizations_organization.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organization) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_aws_service_access_principals"></a> [aws\_service\_access\_principals](#input\_aws\_service\_access\_principals) | AWS service principals granted trusted access across the organization (for example<br/>`sso.amazonaws.com`, `config.amazonaws.com`, `config-multiaccountsetup.amazonaws.com`,<br/>`cloudtrail.amazonaws.com`, `ram.amazonaws.com`). Enabling trusted access is free and is a<br/>prerequisite before registering a member account as a delegated administrator for that service. | `set(string)` | `[]` | no |
| <a name="input_enabled_policy_types"></a> [enabled\_policy\_types](#input\_enabled\_policy\_types) | Organization policy types enabled on the organization root. Defaults to `["SERVICE_CONTROL_POLICY"]`<br/>so guardrail SCPs can be attached to OUs and member accounts immediately. Requires `feature_set = "ALL"`. | `set(string)` | <pre>[<br/>  "SERVICE_CONTROL_POLICY"<br/>]</pre> | no |
| <a name="input_feature_set"></a> [feature\_set](#input\_feature\_set) | Feature set of the AWS Organization: ALL (default, required for SCPs and delegated administrators) or CONSOLIDATED\_BILLING. | `string` | `"ALL"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the AWS Organization. |
| <a name="output_id"></a> [id](#output\_id) | ID of the AWS Organization (for example `o-exampleorgid`). Used in `aws:PrincipalOrgID` IAM conditions. |
| <a name="output_master_account_email"></a> [master\_account\_email](#output\_master\_account\_email) | Email address associated with the organization's management account. |
| <a name="output_master_account_id"></a> [master\_account\_id](#output\_master\_account\_id) | 12-digit AWS account ID of the organization's management (payer) account. |
| <a name="output_root_arn"></a> [root\_arn](#output\_root\_arn) | ARN of the organization root. |
| <a name="output_root_id"></a> [root\_id](#output\_root\_id) | ID of the organization root (`r-...`). Pass this as `parent_id` to top-level `aws/organizational-unit` instances. |
<!-- END_TF_DOCS -->
