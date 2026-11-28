# gcp/iam-deny-policy

An **IAM deny policy**: permissions the listed principals can't use on a project, folder or organization
(and everything below it), whatever the allow policies say.

Deny is evaluated before allow, so this is the tool for "never, even if someone grants Owner by mistake"
guardrails. For example: AI agents may not create, update or delete agents, or nobody may call
read-write MCP tools.

## Things worth knowing

- **v2 syntax everywhere.** Permissions are `<service>.googleapis.com/<resource>.<verb>`
  (`aiplatform.googleapis.com/reasoningEngines.update`). Principals are `principal://...` /
  `principalSet://...` (`principalSet://goog/public:all` for everyone). The module validates both.
- **Conditions are CEL.** `denial_condition` narrows a rule, for example to MCP tools that aren't read-only:
  `api.getAttribute('mcp.googleapis.com/tool.isReadOnly', false) == false`.
- **Not every permission is deniable.** The API rejects permissions that IAM deny doesn't support. Check
  the [supported permissions](https://cloud.google.com/iam/docs/deny-permissions-support) list.
- **Needs `roles/iam.denyAdmin`** on the attachment point, typically granted at the organization.
- **Propagation takes minutes.** Don't assert on a deny immediately after apply.

## Usage

```hcl
module "agent_guardrails" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/iam-deny-policy?ref=gcp-iam-deny-policy-v0.1.0"

  attachment_point = "cloudresourcemanager.googleapis.com/projects/my-project"
  name             = "agent-guardrails"

  rules = [{
    denied_principals  = ["principalSet://agents.global.org-123.system.id.goog/attribute.platformContainer/aiplatform/projects/456"]
    denied_permissions = ["aiplatform.googleapis.com/reasoningEngines.update"]
  }]
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | ~> 1.5 |
| <a name="requirement_google"></a> [google](#requirement\_google) | ~> 8.12 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_google"></a> [google](#provider\_google) | 8.12.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [google_iam_deny_policy.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/iam_deny_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_attachment_point"></a> [attachment\_point](#input\_attachment\_point) | Resource the deny policy is attached to, in its full resource-name form, e.g.<br/>`cloudresourcemanager.googleapis.com/projects/my-project`,<br/>`cloudresourcemanager.googleapis.com/folders/123` or `cloudresourcemanager.googleapis.com/organizations/456`.<br/>The module URL-encodes it into the policy's `parent`. | `string` | n/a | yes |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Human-readable policy name. | `string` | `""` | no |
| <a name="input_name"></a> [name](#input\_name) | Policy ID, unique per attachment point (lowercase letters, digits, hyphens; max 63). | `string` | n/a | yes |
| <a name="input_rules"></a> [rules](#input\_rules) | Deny rules, evaluated before any allow policy. Permissions use the `<service>.googleapis.com/<resource>.<verb>`<br/>form (e.g. `aiplatform.googleapis.com/reasoningEngines.update`), not the IAM `aiplatform.reasoningEngines.update`<br/>form. Principals use the v2 principal syntax (`principal://...`, `principalSet://...`).<br/>  - `denial_condition` — optional CEL expression; the rule only applies when it evaluates to true. | <pre>list(object({<br/>    description           = optional(string, "")<br/>    denied_principals     = list(string)<br/>    exception_principals  = optional(list(string), [])<br/>    denied_permissions    = list(string)<br/>    exception_permissions = optional(list(string), [])<br/>    denial_condition = optional(object({<br/>      title       = string<br/>      expression  = string<br/>      description = optional(string)<br/>    }))<br/>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_attachment_point"></a> [attachment\_point](#output\_attachment\_point) | Resource the policy is attached to. |
| <a name="output_id"></a> [id](#output\_id) | Terraform ID of the deny policy (`<url-encoded attachment point>/<name>`). |
| <a name="output_name"></a> [name](#output\_name) | Policy ID. |
| <a name="output_rule_count"></a> [rule\_count](#output\_rule\_count) | Number of deny rules. |
<!-- END_TF_DOCS -->
