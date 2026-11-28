# gcp/model-armor-floorsetting

A **Model Armor floor setting**: the minimum content-safety filters (prompt injection and jailbreak,
responsible-AI categories, malicious URIs, basic sensitive data) for a project, folder or organization.

At project scope it can also be **enforced on integrated services with no application code**:

- `ai_platform` screens every Gemini call made through Agent Platform (Vertex AI).
- `google_mcp_servers` screens every call to Google-managed remote MCP servers (BigQuery, Cloud SQL, ...).

An agent can't opt out of this by forgetting a callback, which is what makes it a guardrail.

## Things worth knowing

- **One per parent.** Terraform takes over the existing floor setting. It is a singleton the API never
  deletes, so `terraform destroy` doesn't switch it off. Apply `enforce = false` first if that is what you want.
- **Integrated services are project-scope only.** At folder or organization scope, `ai_platform` and
  `google_mcp_servers` are ignored.
- **MCP defaults to `INSPECT_ONLY`.** Google advises against prompt-injection filtering on MCP traffic that
  carries no natural language. Findings are still logged.
- **Basic SDP doesn't flag names or emails.** It covers credit cards, government IDs and credentials. An
  agent that returns customer emails isn't blocked by it.
- **Logging stores payloads.** With `cloud_logging = true`, Model Armor logs the screened prompt and
  response, which may contain sensitive data.

## Usage

```hcl
module "floor" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/model-armor-floorsetting?ref=gcp-model-armor-floorsetting-v0.1.0"

  parent             = "projects/my-project"
  ai_platform        = { mode = "INSPECT_AND_BLOCK" }
  google_mcp_servers = { mode = "INSPECT_ONLY" }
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
| [google_model_armor_floorsetting.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/model_armor_floorsetting) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_ai_platform"></a> [ai\_platform](#input\_ai\_platform) | Screening of prompts and responses sent to Gemini models through Agent Platform (Vertex AI), or null to<br/>leave it off. `mode` is INSPECT\_ONLY (log findings) or INSPECT\_AND\_BLOCK. Project scope only. | <pre>object({<br/>    mode          = optional(string, "INSPECT_AND_BLOCK")<br/>    cloud_logging = optional(bool, true)<br/>  })</pre> | `{}` | no |
| <a name="input_enforce"></a> [enforce](#input\_enforce) | Enforce the floor setting. False keeps it defined but inactive. | `bool` | `true` | no |
| <a name="input_google_mcp_servers"></a> [google\_mcp\_servers](#input\_google\_mcp\_servers) | Screening of tool calls to and responses from Google-managed remote MCP servers (BigQuery, Cloud SQL, ...),<br/>or null to leave it off. Project scope only. Google advises against the prompt-injection filter for MCP<br/>traffic that carries no natural language, which is why INSPECT\_ONLY is the default here. | <pre>object({<br/>    mode          = optional(string, "INSPECT_ONLY")<br/>    cloud_logging = optional(bool, true)<br/>  })</pre> | `null` | no |
| <a name="input_malicious_uri_filter"></a> [malicious\_uri\_filter](#input\_malicious\_uri\_filter) | Detect malicious URIs in prompts and responses. | `bool` | `true` | no |
| <a name="input_multi_language_detection"></a> [multi\_language\_detection](#input\_multi\_language\_detection) | Run detections on non-English text as well. | `bool` | `true` | no |
| <a name="input_parent"></a> [parent](#input\_parent) | Scope of the floor setting: `projects/<PROJECT_ID>`, `folders/<ID>` or `organizations/<ID>`. Integrated services (Agent Platform, MCP) can only be enforced at project scope. | `string` | n/a | yes |
| <a name="input_prompt_injection"></a> [prompt\_injection](#input\_prompt\_injection) | Prompt-injection and jailbreak detection, or null to disable. confidence\_level: LOW\_AND\_ABOVE, MEDIUM\_AND\_ABOVE or HIGH. | <pre>object({<br/>    confidence_level = optional(string, "MEDIUM_AND_ABOVE")<br/>  })</pre> | `{}` | no |
| <a name="input_rai_filters"></a> [rai\_filters](#input\_rai\_filters) | Responsible-AI filters: filter type (SEXUALLY\_EXPLICIT, HATE\_SPEECH, HARASSMENT, DANGEROUS) => confidence level. Empty map disables RAI filtering. | `map(string)` | <pre>{<br/>  "DANGEROUS": "MEDIUM_AND_ABOVE",<br/>  "HARASSMENT": "MEDIUM_AND_ABOVE",<br/>  "HATE_SPEECH": "MEDIUM_AND_ABOVE",<br/>  "SEXUALLY_EXPLICIT": "MEDIUM_AND_ABOVE"<br/>}</pre> | no |
| <a name="input_sensitive_data_basic"></a> [sensitive\_data\_basic](#input\_sensitive\_data\_basic) | Sensitive Data Protection basic detection (credit card numbers, government IDs, credentials, ...). It does not flag names or email addresses. | `bool` | `true` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_enforced"></a> [enforced](#output\_enforced) | Whether enforcement is on. |
| <a name="output_integrated_services"></a> [integrated\_services](#output\_integrated\_services) | Services the floor setting is enforced on (project scope only). |
| <a name="output_name"></a> [name](#output\_name) | Resource name of the floor setting (`<parent>/locations/global/floorSetting`). |
<!-- END_TF_DOCS -->
