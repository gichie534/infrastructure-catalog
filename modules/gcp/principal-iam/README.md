# gcp/principal-iam

Everything **one principal** may touch, in one place: project roles plus resource-scoped roles on buckets,
BigQuery datasets, Secret Manager secrets, Pub/Sub topics and service accounts.

The producer modules in this catalog (`gcs`, `bigquery-dataset`, `secret-manager`, `pubsub-topic`) create
resources and grant nothing. This is the consumer side: you read one module call and know a workload's
blast radius.

## Things worth knowing

- **Any member type.** A service account, a user or group, an **Agent Identity** (`principal://agents...`), or
  a principal set (`principalSet://...`). It doesn't create the principal.
- **BigQuery and `principal://` members.** A dataset's IAM is its access list underneath, and the provider
  rejects `principal://` and `principalSet://` members there ("Failed to parse BigQuery Dataset IAM member
  type"). The module passes them as `iamMember:<member>`, which lands in the access list's `iamMember` field.
- **Additive only.** Every grant is `*_iam_member`, so access granted elsewhere is left alone.
- **Prefer resource scope.** `project_roles` is for roles that are harmless project-wide (quota, logging,
  running query jobs). Put data access on the bucket, dataset or secret.
- **Impersonation is a grant too.** `service_account_roles` defaults to `roles/iam.serviceAccountTokenCreator`
  on the given account: the member may mint short-lived tokens for it. That widens the member's blast radius
  to everything the account can do, so it belongs in this list.

## Usage

```hcl
module "agent_access" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/principal-iam?ref=gcp-principal-iam-v0.1.0"

  project_id = "my-project"
  member     = module.agent.principal # principal://agents.global.org-.../reasoningEngines/123

  project_roles = ["roles/bigquery.jobUser", "roles/mcp.toolUser"]

  bigquery_dataset_roles = {
    analytics = { dataset_id = "analytics", role = "roles/bigquery.dataViewer" }
  }
  # Borrow a service account for a backend that can't log in as an Agent Identity (e.g. Cloud SQL IAM auth).
  service_account_roles = {
    crm_reader = { service_account = module.crm_reader_sa.name }
  }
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
| [google_bigquery_dataset_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/bigquery_dataset_iam_member) | resource |
| [google_project_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/project_iam_member) | resource |
| [google_pubsub_topic_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/pubsub_topic_iam_member) | resource |
| [google_secret_manager_secret_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/secret_manager_secret_iam_member) | resource |
| [google_service_account_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/service_account_iam_member) | resource |
| [google_storage_bucket_iam_member.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/storage_bucket_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bigquery_dataset_roles"></a> [bigquery\_dataset\_roles](#input\_bigquery\_dataset\_roles) | Dataset-level grants keyed by a stable label: `{ analytics = { dataset_id = "analytics", role = "roles/bigquery.dataViewer" } }`. The dataset must be in project\_id. | <pre>map(object({<br/>    dataset_id = string<br/>    role       = string<br/>  }))</pre> | `{}` | no |
| <a name="input_bucket_roles"></a> [bucket\_roles](#input\_bucket\_roles) | Bucket-level grants keyed by a stable label: `{ docs = { bucket = "my-bucket", role = "roles/storage.objectViewer" } }`. | <pre>map(object({<br/>    bucket = string<br/>    role   = string<br/>  }))</pre> | `{}` | no |
| <a name="input_member"></a> [member](#input\_member) | The single IAM member every grant in this module goes to, e.g.<br/>`principal://agents.global.org-123.system.id.goog/resources/aiplatform/projects/456/locations/us-central1/reasoningEngines/789`<br/>(an Agent Identity), `principalSet://...` (a set of agents) or `serviceAccount:<email>`. | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project that holds the project-level grants and owns the referenced resources. | `string` | n/a | yes |
| <a name="input_project_roles"></a> [project\_roles](#input\_project\_roles) | Project-level roles. Keep these to roles that are harmless project-wide (quota, logging, job execution); put data access on the resources below. | `set(string)` | `[]` | no |
| <a name="input_pubsub_topic_roles"></a> [pubsub\_topic\_roles](#input\_pubsub\_topic\_roles) | Topic-level grants keyed by a stable label: `{ events = { topic = "slack-events", role = "roles/pubsub.publisher" } }`. | <pre>map(object({<br/>    topic = string<br/>    role  = string<br/>  }))</pre> | `{}` | no |
| <a name="input_secret_roles"></a> [secret\_roles](#input\_secret\_roles) | Grants on global (auto-replicated) Secret Manager secrets keyed by a stable label: `{ token = { secret_id = "slack-bot-token", role = "roles/secretmanager.secretAccessor" } }`. | <pre>map(object({<br/>    secret_id = string<br/>    role      = optional(string, "roles/secretmanager.secretAccessor")<br/>  }))</pre> | `{}` | no |
| <a name="input_service_account_roles"></a> [service\_account\_roles](#input\_service\_account\_roles) | Grants ON service accounts keyed by a stable label, typically to let the member impersonate one:<br/>`{ crm_reader = { service_account = "projects/<p>/serviceAccounts/<email>" } }` grants<br/>roles/iam.serviceAccountTokenCreator (mint short-lived access tokens for that account, no key).<br/>`service_account` is the account's resource name (the service-account module's `name` output). | <pre>map(object({<br/>    service_account = string<br/>    role            = optional(string, "roles/iam.serviceAccountTokenCreator")<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_grants"></a> [grants](#output\_grants) | Resource-scoped grants by kind, label => "<resource> <role>". Handy for asserting a principal's blast radius. |
| <a name="output_member"></a> [member](#output\_member) | The member every grant went to. |
| <a name="output_project_roles"></a> [project\_roles](#output\_project\_roles) | Project-level roles granted. |
<!-- END_TF_DOCS -->
