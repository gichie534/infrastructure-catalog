# aws/scp

Provisions a single **AWS Organizations Service Control Policy (SCP)** (`aws_organizations_policy`) and
attaches it to one or more roots, Organizational Units, or member accounts.

## Things worth knowing

- **SCPs set maximum permissions; they never grant access.** With AWS's default `FullAWSAccess` SCP
  attached across the tree, custom guardrail SCPs normally use `Deny` statements (deny leaving the
  organization, deny unapproved regions, deny expensive bare-metal instance families).
- **5,120-byte size limit and 5 SCPs per target.** AWS Organizations limits each SCP document to 5,120
  bytes and allows at most 5 SCPs directly attached per root, OU, or account (including `FullAWSAccess`).
  Group related `Deny` statements for a single OU into one cohesive SCP per concern.
- **Management account immunity.** An SCP attached to the organization root still **never** applies to
  principals in the management account itself — test and run workloads in member accounts.

## Usage

```hcl
module "labs_guardrails" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/scp?ref=aws-scp-v0.1.0"

  name        = "labs-guardrails"
  description = "Prevent member accounts in the labs OU from leaving the organization."
  target_ids  = [module.labs_ou.id]

  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyLeaveOrganization"
        Effect   = "Deny"
        Action   = ["organizations:LeaveOrganization"]
        Resource = "*"
      }
    ]
  })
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
| [aws_organizations_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy) | resource |
| [aws_organizations_policy_attachment.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_policy_attachment) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_description"></a> [description](#input\_description) | Human-readable explanation of what this Service Control Policy enforces (up to 512 characters). | `string` | `""` | no |
| <a name="input_name"></a> [name](#input\_name) | Name of the Service Control Policy (1-128 characters, unique within the organization). | `string` | n/a | yes |
| <a name="input_policy_json"></a> [policy\_json](#input\_policy\_json) | IAM-formatted JSON policy document for the Service Control Policy (max 5,120 bytes excluding whitespace constraints enforced by AWS Organizations). | `string` | n/a | yes |
| <a name="input_skip_destroy"></a> [skip\_destroy](#input\_skip\_destroy) | When true, destroying the Terraform resource leaves the SCP and its attachments intact in AWS Organizations (useful for break-glass guardrails). | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the Service Control Policy. | `map(string)` | `{}` | no |
| <a name="input_target_ids"></a> [target\_ids](#input\_target\_ids) | Set of organization root IDs (`r-...`), Organizational Unit IDs (`ou-...`), or 12-digit AWS account IDs to attach this SCP to. | `set(string)` | `[]` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the Service Control Policy. |
| <a name="output_id"></a> [id](#output\_id) | ID of the Service Control Policy (`p-...`). |
| <a name="output_name"></a> [name](#output\_name) | Name of the Service Control Policy. |
| <a name="output_target_ids"></a> [target\_ids](#output\_target\_ids) | Set of root, OU, and account IDs the Service Control Policy is attached to. |
<!-- END_TF_DOCS -->
