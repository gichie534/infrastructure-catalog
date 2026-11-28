# gcp/agent-gateway

A Google-managed **Agent Gateway** in Agent-to-Anywhere (egress) mode: the policy enforcement point for
every outbound call an Agent Runtime agent makes (model calls, platform APIs, MCP tools). It includes:

1. the gateway, pointed at the project's regional **Agent Registry**;
2. an **IAP authorization extension and policy** attached to the gateway (without it the gateway blocks
   everything);
3. **Agent Registry entries** for each destination the agent may reach (`endpoints`, `mcp_servers`);
4. an **IAM unified access policy** granting `iap.resources.egressViaIAP` to the agent identities, for
   registered destinations only, bound to the project.

The agent is bound to the gateway on the agent side (`gcp/agent-runtime` → `agent_gateway.egress`).

> **Preview.** Agent Gateway needs early-access enrollment. The organization must not enforce
> `constraints/iam.managed.disableAccessPolicyBindings` (it is on by default for new organizations).
> This module is validated against the provider schema. Run its Terratest in an enrolled project before
> relying on it.

## Things worth knowing

- **Default deny.** Once an agent is bound, every outbound call goes through the gateway, including
  Sessions, Memory Bank, logging and tracing. Register all of them. If you don't, invocations fail with
  HTTP 498.
- **Hostnames match exactly.** No wildcards. Register every variant the SDK resolves to: standard,
  `<region>-` regional, `.mtls.` and `.rep.` hosts.
- **Start in `dry_run`.** IAP then only logs denials. Read the logs, register what's missing, then set
  `dry_run = false`.
- **Binding archives revisions.** Binding or unbinding an agent archives all its existing revisions, and
  is only accepted while traffic is "always latest".
- **One gateway per project and region.** All Agent Runtime agents in a project and region must bind to
  the same egress gateway.

## Usage

```hcl
module "gateway" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/agent-gateway?ref=gcp-agent-gateway-v0.1.0"

  project_id        = "my-project"
  region            = "us-central1"
  name              = "agents-egress"
  egress_principals = [module.agent.project_principal_set]

  endpoints   = { aiplatform = { url = "https://us-central1-aiplatform.googleapis.com" } }
  mcp_servers = { bigquery = { url = "https://bigquery.googleapis.com/mcp" } }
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
| [google_agent_registry_service.endpoint](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/agent_registry_service) | resource |
| [google_agent_registry_service.mcp](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/agent_registry_service) | resource |
| [google_iam_project_access_policy.egress](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/iam_project_access_policy) | resource |
| [google_iam_projects_policy_binding.egress](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/iam_projects_policy_binding) | resource |
| [google_network_security_authz_policy.iap](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_security_authz_policy) | resource |
| [google_network_services_agent_gateway.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_services_agent_gateway) | resource |
| [google_network_services_authz_extension.iap](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/network_services_authz_extension) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_dry_run"></a> [dry\_run](#input\_dry\_run) | Run the IAP authorization in DRY\_RUN (audit-only) mode: denials are logged but traffic passes. Start here; flip to false once the logs are clean. | `bool` | `true` | no |
| <a name="input_egress_principals"></a> [egress\_principals](#input\_egress\_principals) | Agent identities allowed to send traffic through the gateway to REGISTERED destinations, e.g. a single<br/>agent `principal://...` or every agent in a project `principalSet://.../attribute.platformContainer/aiplatform/projects/<n>`.<br/>Everything else is denied: an Agent-to-Anywhere gateway is default-deny. | `list(string)` | n/a | yes |
| <a name="input_endpoints"></a> [endpoints](#input\_endpoints) | Plain HTTP/gRPC destinations to register in Agent Registry, keyed by service ID (lowercase, hyphens).<br/>Hostname matching is exact — register every variant the agent's SDK resolves to (standard, regional, mTLS). | <pre>map(object({<br/>    url              = string<br/>    display_name     = optional(string)<br/>    protocol_binding = optional(string, "HTTP_JSON")<br/>  }))</pre> | `{}` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Labels applied to the gateway and its authorization resources. | `map(string)` | `{}` | no |
| <a name="input_mcp_servers"></a> [mcp\_servers](#input\_mcp\_servers) | Remote MCP servers to register in Agent Registry, keyed by service ID, e.g. `{ bigquery = { url = "https://bigquery.googleapis.com/mcp" } }`. | <pre>map(object({<br/>    url          = string<br/>    display_name = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_name"></a> [name](#input\_name) | Gateway name (also used as a prefix for the authorization extension, policy and access policy). | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project that hosts the gateway, its Agent Registry entries and the access policy. | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Gateway region. Must match the region of the Agent Runtime agents bound to it. | `string` | n/a | yes |
| <a name="input_registry"></a> [registry](#input\_registry) | Agent Registry the gateway checks destinations against. Null derives the regional registry of project\_id/region. | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_dry_run"></a> [dry\_run](#output\_dry\_run) | Whether IAP authorization only audits (true) or enforces (false). |
| <a name="output_gateway"></a> [gateway](#output\_gateway) | Gateway resource name (`projects/<p>/locations/<region>/agentGateways/<name>`) — what an agent's `agent_gateway.egress` takes. |
| <a name="output_id"></a> [id](#output\_id) | Terraform ID of the gateway. |
| <a name="output_registered_destinations"></a> [registered\_destinations](#output\_registered\_destinations) | Registry resource names of every registered endpoint and MCP server, by service ID. |
| <a name="output_registry"></a> [registry](#output\_registry) | Agent Registry the gateway checks destinations against. |
<!-- END_TF_DOCS -->
