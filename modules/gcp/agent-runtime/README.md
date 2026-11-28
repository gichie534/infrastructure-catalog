# gcp/agent-runtime

An **Agent Runtime instance** (Gemini Enterprise Agent Platform, API resource `reasoningEngines`) with its
own **Agent Identity**, created as a *shell*: identity, Memory Bank settings and who may invoke it, but no
agent code. A deploy pipeline ships the code later with the Agent Platform
SDK, and every code update becomes an immutable **revision** of the same engine.

## Things worth knowing

- **The engine must outlive the code.** The agent identity principal is derived from the engine ID
  (`principal://agents.global.org-<ORG>.system.id.goog/.../reasoningEngines/<ID>`). Re-creating the engine
  mints a new principal and every IAM grant made to the old one stops applying, with no error. So this
  module creates the engine once and ignores the fields a deploy pipeline owns (`agent_framework`,
  `class_methods`, `source_code_spec`, `package_spec`, `container_spec` and the whole `deployment_spec`).
  `terraform apply` never rolls code back.
- **Scaling and Agent Gateway bindings belong to the pipeline.** The API rejects a `deployment_spec` on an
  engine with no code yet, so min/max instances, resource limits, concurrency, env and
  `agent_gateway_config` are set by the deploy pipeline with (or after) the first code deployment.
- **Two principals are exported.** `principal` is this agent; grant it sensitive, per-agent access.
  `project_principal_set` is every agent in the project; it survives engine re-creation and suits baseline
  grants (quota, logging, traces).
- **Invokers are scoped to the engine.** `invoker_members` get `invoker_role` on this engine only. A
  project-level `roles/aiplatform.user` would also let them query or modify every other agent.
- **`force_destroy`.** A used engine has sessions and memories; without `deletion_policy = FORCE` destroy fails.

## Usage

```hcl
module "agent" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/agent-runtime?ref=gcp-agent-runtime-v0.1.0"

  project_id   = "my-project"
  region       = "us-central1"
  display_name = "business-insights"

  invoker_members = {
    slack_worker = "serviceAccount:slack-worker@my-project.iam.gserviceaccount.com"
  }
}

# module.agent.principal       -> grant BigQuery / Cloud SQL / GCS access to the agent
# module.agent.engine_id       -> the deploy pipeline pushes revisions to this engine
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
| [google_vertex_ai_reasoning_engine.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/vertex_ai_reasoning_engine) | resource |
| [google_vertex_ai_reasoning_engine_iam_member.invoker](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/vertex_ai_reasoning_engine_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_description"></a> [description](#input\_description) | Free-text description shown in the console. | `string` | `""` | no |
| <a name="input_display_name"></a> [display\_name](#input\_display\_name) | Display name of the reasoning engine resource. | `string` | n/a | yes |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Delete the engine even while it still has sessions, memories or revisions (deletion\_policy = FORCE). Without it, destroy fails once the agent has been used. | `bool` | `false` | no |
| <a name="input_invoker_members"></a> [invoker\_members](#input\_invoker\_members) | Principals allowed to call the agent, as a map of stable label => IAM member string<br/>(e.g. `{ slack_worker = "serviceAccount:worker@p.iam.gserviceaccount.com" }`). Granted `invoker_role` on<br/>THIS reasoning engine only — never project-wide, which would also let them query or modify other agents. | `map(string)` | `{}` | no |
| <a name="input_invoker_role"></a> [invoker\_role](#input\_invoker\_role) | Role granted to invoker\_members on the reasoning engine. roles/aiplatform.user covers query, streamQuery and the session class methods. | `string` | `"roles/aiplatform.user"` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Labels applied to the reasoning engine. | `map(string)` | `{}` | no |
| <a name="input_memory_bank"></a> [memory\_bank](#input\_memory\_bank) | Memory Bank configuration. Null (default) keeps the platform defaults (Memory Bank stays available to the<br/>agent; nothing is customised here).<br/>  - `default_ttl`              — e.g. "2592000s" (30 days); null keeps memories until deleted.<br/>  - `disable_memory_revisions` — stop keeping a revision history per memory.<br/>  - `managed_topics`           — subset of USER\_PERSONAL\_INFO, USER\_PREFERENCES, KEY\_CONVERSATION\_DETAILS,<br/>                                 EXPLICIT\_INSTRUCTIONS that the platform should extract.<br/>  - `custom_topics`            — map of label => description for domain-specific memories. | <pre>object({<br/>    default_ttl              = optional(string)<br/>    disable_memory_revisions = optional(bool, false)<br/>    managed_topics           = optional(list(string), [])<br/>    custom_topics            = optional(map(string), {})<br/>  })</pre> | `null` | no |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project to create the Agent Runtime instance in (aiplatform.googleapis.com must be enabled). | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Agent Runtime region, e.g. us-central1. The agent identity principal and every revision live here. | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_effective_identity"></a> [effective\_identity](#output\_effective\_identity) | The agent identity as reported by the platform (SPIFFE path, without the principal:// scheme). |
| <a name="output_engine_id"></a> [engine\_id](#output\_engine\_id) | Numeric reasoning engine ID (the last path segment). The deploy pipeline needs this to push revisions. |
| <a name="output_id"></a> [id](#output\_id) | Terraform ID of the reasoning engine. |
| <a name="output_invoker_members"></a> [invoker\_members](#output\_invoker\_members) | Members granted invoker\_role on the engine. |
| <a name="output_principal"></a> [principal](#output\_principal) | IAM member string for THIS agent (`principal://...`). Grant data access to this, not to a service account. |
| <a name="output_project_principal_set"></a> [project\_principal\_set](#output\_project\_principal\_set) | IAM member string for EVERY Agent Runtime agent in the project (`principalSet://.../attribute.platformContainer/aiplatform/projects/<number>`). Survives engine re-creation — use it for baseline, non-sensitive grants. |
| <a name="output_query_url"></a> [query\_url](#output\_query\_url) | REST endpoint for `:query` (class methods such as async\_create\_session). |
| <a name="output_region"></a> [region](#output\_region) | Region the agent runs in. |
| <a name="output_resource_name"></a> [resource\_name](#output\_resource\_name) | Full resource name `projects/<project>/locations/<region>/reasoningEngines/<id>` — what clients query. |
| <a name="output_stream_query_url"></a> [stream\_query\_url](#output\_stream\_query\_url) | REST endpoint for `:streamQuery?alt=sse` (async\_stream\_query). |
| <a name="output_trust_domain"></a> [trust\_domain](#output\_trust\_domain) | Agent identity trust domain (`agents.global.org-<ORG_ID>.system.id.goog` or `agents.global.proj-<NUMBER>.system.id.goog`). |
<!-- END_TF_DOCS -->
