# gcp/cloud-run-service

A **Cloud Run (v2) service** whose configuration Terraform owns and whose image a deploy pipeline owns.

Terraform sets the runtime service account, env, scaling, timeout, ingress and who may invoke it. The image
is only used when the service is first created (`bootstrap_image`, Google's public hello container by
default). After that the pipeline runs `gcloud run deploy --image ...` and Terraform ignores the image.

## Things worth knowing

- **Terraform never rolls a release back.** `template[0].containers[0].image`, `client` and `client_version`
  are in `ignore_changes`. A config change in Terraform (env, scaling) still creates a new revision, and
  that revision keeps the image currently deployed.
- **`allow_unauthenticated` uses `invoker_iam_disabled`, not `allUsers`.** It turns off the IAM invoker check
  for webhook callers that can't present a Google token (Slack, GitHub). It works under domain-restricted
  sharing, where an `allUsers` grant is rejected. The app must then authenticate requests itself.
- **Private by default.** With `allow_unauthenticated = false`, only `invoker_members` (for example a
  Pub/Sub push service account) can call it.
- **No secrets in env.** Pass secret *names* and read the values at runtime with the service account's
  `secretAccessor` grant. Cloud Run's `secret_key_ref` env resolves at instance start and fails the
  deployment if the secret has no version yet.
- **Always pass a dedicated service account.** The default compute service account is project Editor.

## Usage

```hcl
module "worker" {
  source = "git::https://github.com/<github-org>/infrastructure-catalog.git//modules/gcp/cloud-run-service?ref=gcp-cloud-run-service-v0.1.0"

  project_id            = "my-project"
  region                = "us-central1"
  name                  = "slack-worker"
  service_account_email = "slack-worker@my-project.iam.gserviceaccount.com"
  timeout               = "600s"

  invoker_members = {
    pubsub_push = "serviceAccount:slack-push@my-project.iam.gserviceaccount.com"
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
| [google_cloud_run_v2_service.this](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_v2_service) | resource |
| [google_cloud_run_v2_service_iam_member.invoker](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/cloud_run_v2_service_iam_member) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allow_unauthenticated"></a> [allow\_unauthenticated](#input\_allow\_unauthenticated) | Turn off the Cloud Run IAM invoker check (`invoker_iam_disabled`). Needed for callers that can't present a<br/>Google identity token, such as Slack or GitHub webhooks — the application must then authenticate requests<br/>itself (e.g. verify a signature). Unlike granting allUsers, this works under domain-restricted sharing. | `bool` | `false` | no |
| <a name="input_bootstrap_image"></a> [bootstrap\_image](#input\_bootstrap\_image) | Image used ONLY when the service is first created. After that the deploy pipeline owns the image<br/>(`gcloud run deploy --image ...`) and Terraform ignores it, so `apply` never rolls a release back.<br/>The default is Google's public hello-world container, which listens on $PORT. | `string` | `"us-docker.pkg.dev/cloudrun/container/hello"` | no |
| <a name="input_concurrency"></a> [concurrency](#input\_concurrency) | Maximum concurrent requests per instance. | `number` | `40` | no |
| <a name="input_cpu"></a> [cpu](#input\_cpu) | CPU limit per instance, e.g. "1". | `string` | `"1"` | no |
| <a name="input_cpu_idle"></a> [cpu\_idle](#input\_cpu\_idle) | Throttle CPU outside requests (request-based billing). Set false only for background work after the response is sent. | `bool` | `true` | no |
| <a name="input_deletion_protection"></a> [deletion\_protection](#input\_deletion\_protection) | Block `terraform destroy` of the service. Labs and tests set false. | `bool` | `true` | no |
| <a name="input_env"></a> [env](#input\_env) | Plain environment variables. Put secrets in Secret Manager and read them at runtime instead. | `map(string)` | `{}` | no |
| <a name="input_ingress"></a> [ingress](#input\_ingress) | Who can reach the service over the network: INGRESS\_TRAFFIC\_ALL, INGRESS\_TRAFFIC\_INTERNAL\_ONLY or INGRESS\_TRAFFIC\_INTERNAL\_LOAD\_BALANCER. | `string` | `"INGRESS_TRAFFIC_ALL"` | no |
| <a name="input_invoker_members"></a> [invoker\_members](#input\_invoker\_members) | Principals granted roles/run.invoker on the service, as stable label => IAM member (e.g. a Pub/Sub push service account). | `map(string)` | `{}` | no |
| <a name="input_labels"></a> [labels](#input\_labels) | Labels applied to the service. | `map(string)` | `{}` | no |
| <a name="input_max_instances"></a> [max\_instances](#input\_max\_instances) | Maximum instances. | `number` | `3` | no |
| <a name="input_memory"></a> [memory](#input\_memory) | Memory limit per instance, e.g. "512Mi". | `string` | `"512Mi"` | no |
| <a name="input_min_instances"></a> [min\_instances](#input\_min\_instances) | Minimum instances (0 = scale to zero). | `number` | `0` | no |
| <a name="input_name"></a> [name](#input\_name) | Service name (lowercase letters, digits and hyphens; max 49 characters). | `string` | n/a | yes |
| <a name="input_project_id"></a> [project\_id](#input\_project\_id) | Project to deploy the service in (run.googleapis.com must be enabled). | `string` | n/a | yes |
| <a name="input_region"></a> [region](#input\_region) | Cloud Run region, e.g. us-central1. | `string` | n/a | yes |
| <a name="input_service_account_email"></a> [service\_account\_email](#input\_service\_account\_email) | Runtime service account. Always pass a dedicated one; the default compute service account is project Editor. | `string` | n/a | yes |
| <a name="input_timeout"></a> [timeout](#input\_timeout) | Request timeout, e.g. "300s" (max "3600s"). | `string` | `"300s"` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | Full resource ID of the service. |
| <a name="output_invoker_members"></a> [invoker\_members](#output\_invoker\_members) | Members granted roles/run.invoker. |
| <a name="output_location"></a> [location](#output\_location) | Region of the service. |
| <a name="output_name"></a> [name](#output\_name) | Service name (what `gcloud run deploy <name>` takes). |
| <a name="output_service_account_email"></a> [service\_account\_email](#output\_service\_account\_email) | Runtime service account. |
| <a name="output_uri"></a> [uri](#output\_uri) | HTTPS URL of the service. Also the audience for identity tokens that invoke it. |
<!-- END_TF_DOCS -->
