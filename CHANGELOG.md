# Changelog

All notable changes to the modules in this catalog are recorded here. Modules are consumed by
pinned git tag (`<provider>-<name>-vX.Y.Z`), so each entry maps to a released tag. Versioning follows
the `release-module` steering:

- **MAJOR** — breaking change to a module's public contract (inputs/outputs).
- **MINOR** — backward-compatible additions (new optional inputs, new outputs, opt-in behaviour).
- **PATCH** — fixes that don't change the contract (bug fixes, refactors, docs/tests).

## aws-sagemaker-studio-domain-v0.1.0

New module: an **Amazon SageMaker Studio Domain** (`aws_sagemaker_domain`), user profiles, and a scoped
execution IAM role.

- **Inputs:** `name`, `vpc_id`, `subnet_ids` (required); `auth_mode`, `app_network_access_type`,
  `home_efs_retention_policy`, `user_profiles`, `s3_bucket_arns`, `additional_policy_arns`, `tags`.
- **Outputs:** `domain_id`, `domain_arn`, `domain_url`, `home_efs_file_system_id`, `execution_role_arn`,
  `user_profile_names`.

## aws-sagemaker-model-registry-v0.1.0

New module: a **SageMaker Model Package Group** (`aws_sagemaker_model_package_group`) paired with a
scoped SageMaker execution IAM role supporting training, processing, pipelines, inference endpoints,
VPC ENIs, and optional Feature Store access.

- **Inputs:** `name` (required); `description`, `s3_bucket_arns`, `enable_feature_store_access`,
  `additional_policy_arns`, `additional_inline_policies`, `tags`.
- **Outputs:** `model_package_group_name`, `model_package_group_arn`, `execution_role_arn`,
  `execution_role_name`.

## aws-sagemaker-feature-group-v0.1.0

New module: a **SageMaker Feature Store Feature Group** (`aws_sagemaker_feature_group`) with offline S3
store (Glue catalog table) and optional low-latency online store.

- **Inputs:** `name`, `role_arn`, `record_identifier_feature_name`, `event_time_feature_name`,
  `features`, `offline_store_s3_uri` (required); `description`, `offline_store_kms_key_id`,
  `disable_glue_table_creation`, `enable_online_store`, `tags`.
- **Outputs:** `name`, `arn`, `offline_store_s3_uri`.

## aws-s3-bucket-notifications-v0.1.0

New module: **S3 bucket event notifications** (`aws_s3_bucket_notification`) routing object events to
Lambda functions (with matching `aws_lambda_permission`) and/or EventBridge.

- **Inputs:** `bucket_id`, `bucket_arn` (required); `enable_eventbridge`, `lambda_notifications`.
- **Outputs:** `id`, `bucket_id`.

## aws-lex-v2-bot-v0.1.0

New module: an **Amazon Lex V2 bot** (`aws_lexv2models_bot`) with locale, intents, IAM service role,
and optional Lambda fulfillment permission.

- **Inputs:** `name`, `intents` (required); `description`, `locale_id`, `voice_id`, `voice_engine`,
  `nlu_confidence_threshold`, `idle_session_ttl_in_seconds`, `child_directed`,
  `fulfillment_lambda_name`, `tags`.
- **Outputs:** `bot_id`, `bot_arn`, `bot_name`, `locale_id`, `voice_id`, `role_arn`, `intent_ids`.

## aws-lambda-event-source-mapping-v0.1.0

New module: a **Lambda Event Source Mapping** (`aws_lambda_event_source_mapping`) for streaming/queue
triggers such as Kinesis Data Streams, DynamoDB Streams, or SQS.

- **Inputs:** `function_name`, `event_source_arn` (required); `enabled`, `starting_position`,
  `batch_size`, `maximum_batching_window_in_seconds`, `bisect_batch_on_function_error`,
  `maximum_retry_attempts`, `destination_on_failure_arn`, `filter_patterns`, `tags`.
- **Outputs:** `id`, `arn`, `state`, `function_arn`.

## aws-guardduty-detector-v0.1.0

New module: an **Amazon GuardDuty detector** (`aws_guardduty_detector`) with configurable finding
publishing frequency and S3 protection data sources.

- **Inputs:** `enable`, `finding_publishing_frequency`, `enable_s3_logs`, `tags`.
- **Outputs:** `detector_id`, `arn`, `account_id`.

## aws-glue-etl-v0.1.0

New module: an **AWS Glue Catalog database**, optional catalog tables, an optional Glue ETL job (Python
Shell or Spark), and a scoped Glue IAM execution role.

- **Inputs:** `database_name` (required); `database_description`, `tables`, `job`, `s3_bucket_arns`,
  `additional_inline_policies`, `tags`.
- **Outputs:** `database_name`, `database_arn`, `table_names`, `job_name`, `job_arn`, `role_arn`.

## aws-config-compliance-v0.1.0

New module: an **AWS Config configuration recorder**, delivery channel, IAM role, and AWS-managed
compliance rules (`aws_config_config_rule`).

- **Inputs:** `name`, `delivery_bucket_name`, `delivery_bucket_arn` (required); `delivery_prefix`,
  `delivery_frequency`, `record_all_supported`, `include_global_resource_types`, `resource_types`,
  `is_enabled`, `managed_rules`, `tags`.
- **Outputs:** `recorder_id`, `role_arn`, `rule_arns`.

## aws-cloudwatch-monitoring-v0.1.0

New module: **CloudWatch dashboards**, metric alarms, and log-based metric filter alarms with shared
default alarm/OK SNS actions.

- **Inputs:** `dashboards`, `metric_alarms`, `log_metric_alarms`, `default_alarm_actions`,
  `default_ok_actions`, `tags`.
- **Outputs:** `dashboard_arns`, `metric_alarm_arns`, `log_metric_alarm_arns`.

## aws-athena-workgroup-v0.1.0

New module: an **Amazon Athena workgroup** (`aws_athena_workgroup`) with S3 query result output,
encryption, scan-byte guardrails, and optional saved named queries.

- **Inputs:** `name`, `output_location` (required); `description`, `encryption_option`, `kms_key_arn`,
  `bytes_scanned_cutoff_per_query`, `enforce_workgroup_configuration`,
  `publish_cloudwatch_metrics_enabled`, `force_destroy`, `named_queries`, `tags`.
- **Outputs:** `name`, `arn`, `named_query_ids`.

## cloudflare-dns-records-v0.1.0

New module: manages **Cloudflare DNS records** (`cloudflare_dns_record`, Cloudflare provider `>= 5.0`)
inside an existing Cloudflare zone without owning `cloudflare_zone` itself.

- **Inputs:** `zone_id` or `zone_name` (exactly one required via precondition), `records` (map keyed by
  caller-chosen stable label so multiple records can share a name/type such as `NS` delegations or apex
  `TXT` records).
- **Outputs:** `zone_id`, `record_ids`, `record_names`.
- Plan-time validations reject `proxied = true` on non-proxiable types or non-automatic TTLs (`ttl != 1`),
  and require `priority` on `MX` records.

## aws-scp-v0.1.0

New module: a single **AWS Organizations Service Control Policy (SCP)** (`aws_organizations_policy`) and
its attachments to zero or more roots, Organizational Units, or member accounts.

- **Inputs:** `name`, `policy_json` (required); `description` (default `""`), `target_ids` (default `[]`),
  `skip_destroy` (default `false`), `tags`.
- **Outputs:** `id`, `arn`, `name`, `target_ids`.

## aws-organization-account-v0.1.0

New module: a single **AWS Organizations member account** (`aws_organizations_account`) inside an
Organizational Unit or root, mirroring `gcp/project` for directory-as-hierarchy trees.

- **Inputs:** `name`, `email`, `parent_id` (required); `role_name` (default
  `OrganizationAccountAccessRole`), `iam_user_access_to_billing` (default `ALLOW`), `close_on_deletion`
  (default `false` to prevent accidental 90-day email quarantine and account-closure quota burn), `tags`.
- **Outputs:** `id`, `arn`, `name`, `email`, `management_access_role_arn`.

## aws-organizational-unit-v0.1.0

New module: a single **AWS Organizations Organizational Unit (OU)** (`aws_organizations_organizational_unit`),
mirroring `gcp/folder` for top-level (`r-...`) and nested (`ou-...`) hierarchy nodes alike.

- **Inputs:** `name`, `parent_id` (required); `tags`.
- **Outputs:** `id`, `arn`, `name`.

## aws-organization-v0.1.0

New module: the root **AWS Organization** (`aws_organizations_organization`) with governance policy types
and trusted AWS service principals.

- **Inputs:** `feature_set` (default `ALL`), `aws_service_access_principals` (default `[]`),
  `enabled_policy_types` (default `["SERVICE_CONTROL_POLICY"]`).
- **Outputs:** `id`, `arn`, `root_id`, `root_arn`, `master_account_id`, `master_account_email`.
- A precondition enforces `feature_set = "ALL"` whenever `enabled_policy_types` is non-empty.

## gcp-cloud-sql-postgres-v0.4.0

Private Service Connect and the Cloud SQL Data API, so an instance can be used with no VPC at all (for
example only through the Cloud SQL remote MCP server).

- **New inputs:** `psc_enabled` (default `false`), `psc_allowed_consumer_projects` (default: the instance's
  own project), `data_api_access` (`ALLOW_DATA_API`, `DISALLOW_DATA_API`, or `null` for the platform default).
- **`network` is now optional** (default `null`). A precondition requires `network`, `psc_enabled = true`, or
  both. Existing callers that pass `network` are unaffected.
- **New outputs:** `service_account_email_address`, `data_api_access`, `psc_service_attachment_link` (null
  unless `psc_enabled`), `dns_name`.
- Read replicas get the same PSC configuration as the primary.
- **Provider constraint raised** to `hashicorp/google >= 8.12` (for `data_api_access`). Consumers locked to
  7.x need `terraform init -upgrade`.
- New example: `examples/psc`.

## gcp-pubsub-topic-v0.2.0

Push subscriptions, for HTTPS receivers such as a private Cloud Run service.

- **New input:** `push_subscriptions`, keyed by name: `push_endpoint` and `oidc_service_account_email`
  (required); `audience` (default: the endpoint), `ack_deadline_seconds` (default 60, 10–600),
  `retry_minimum_backoff` / `retry_maximum_backoff` (defaults `10s` / `600s`), `no_wrapper`,
  `message_retention_duration`, `expiration_ttl`.
- Every push is signed with an OIDC token for `oidc_service_account_email`, so the receiver can stay private.
  Grant that account `roles/run.invoker` (or the receiver's equivalent).
- **`subscription_ids` now includes push subscriptions** as well as pull ones. Pull-only callers see no change.

## gcp-agent-runtime-v0.1.0

New module: an **Agent Runtime instance** (`reasoningEngines`) with its own Agent Identity, created as a shell
that a deploy pipeline later fills with code (each code update is a revision).

- **Inputs:** `project_id`, `region`, `display_name` (required); `description`, `labels`, `memory_bank`,
  `invoker_members`, `invoker_role`, `force_destroy`.
- **Outputs:** `id`, `engine_id`, `resource_name`, `region`, `query_url`, `stream_query_url`,
  `effective_identity`, `principal`, `project_principal_set`, `trust_domain`, `invoker_members`.
- Fields owned by the deploy pipeline (code, class methods, `deployment_spec`) are ignored, so `apply` never
  rolls code back. Re-creating the engine mints a new principal and orphans its IAM grants.
- Invokers are granted on this engine only, not project-wide.

## gcp-agent-gateway-v0.1.0

New module (**preview**, needs early-access enrollment): an **Agent Gateway** in Agent-to-Anywhere (egress)
mode, with its IAP authorization extension and policy, Agent Registry entries, and an IAM access policy
for the agent identities.

- **Inputs:** `project_id`, `region`, `name`, `egress_principals` (required); `registry`, `endpoints`,
  `mcp_servers`, `dry_run`, `labels`.
- **Outputs:** `gateway`, `id`, `registry`, `registered_destinations`, `dry_run`.
- Default deny with exact hostname matching. Start with `dry_run`, register what the logs show, then enforce.
- Validated against the provider schema only. Run its Terratest in an enrolled project before relying on it.

## gcp-cloud-run-service-v0.1.0

New module: a **Cloud Run (v2) service** whose configuration Terraform owns and whose image a deploy
pipeline owns.

- **Inputs:** `project_id`, `region`, `name`, `service_account_email` (required); `bootstrap_image`, `env`,
  `ingress`, `allow_unauthenticated`, `invoker_members`, `min_instances` (default 0), `max_instances`, `cpu`,
  `memory`, `cpu_idle` (default `true`), `concurrency`, `timeout`, `deletion_protection`, `labels`.
- **Outputs:** `name`, `id`, `uri`, `location`, `service_account_email`, `invoker_members`.
- The image is in `ignore_changes`, so Terraform never rolls a release back.
- `allow_unauthenticated` uses `invoker_iam_disabled` rather than an `allUsers` grant, which also works under
  domain-restricted sharing. Private by default.

## gcp-iam-deny-policy-v0.1.0

New module: an **IAM deny policy** on a project, folder or organization.

- **Inputs:** `attachment_point`, `name`, `rules` (required); `display_name`.
- **Outputs:** `id`, `name`, `attachment_point`, `rule_count`.
- Validates v2 permission (`<service>.googleapis.com/<resource>.<verb>`) and principal syntax. Rules accept
  CEL `denial_condition`s.
- Needs `roles/iam.denyAdmin` on the attachment point. Denials take minutes to propagate.

## gcp-model-armor-floorsetting-v0.1.0

New module: a **Model Armor floor setting** for a project, folder or organization, optionally enforced on
Agent Platform (Gemini) calls and Google-managed MCP servers at project scope.

- **Inputs:** `parent` (required); `enforce`, `ai_platform`, `google_mcp_servers` (default `INSPECT_ONLY`),
  `prompt_injection`, `malicious_uri_filter`, `rai_filters`, `sensitive_data_basic`, `multi_language_detection`.
- **Outputs:** `name`, `integrated_services`, `enforced`.
- The floor setting is a singleton the API never deletes: `terraform destroy` doesn't switch it off. Apply
  `enforce = false` first.

## gcp-monitoring-v0.1.0

New module: **dashboards and alert policies** for any workload. Metric types, filters and thresholds are
inputs.

- **Inputs:** `project_id` (required); `dashboards`, `threshold_alerts`, `log_match_alerts`,
  `notification_channel_ids`, `user_labels`.
- **Outputs:** `dashboard_ids`, `alert_policy_ids`.
- Log-match alerts require a notification rate limit (default 5 minutes).

## gcp-principal-iam-v0.1.0

New module: every grant for **one principal** in one place: project roles plus roles on buckets, BigQuery
datasets, secrets, Pub/Sub topics and service accounts.

- **Inputs:** `project_id`, `member` (required); `project_roles`, `bucket_roles`, `bigquery_dataset_roles`,
  `secret_roles`, `service_account_roles`, `pubsub_topic_roles`.
- **Outputs:** `member`, `project_roles`, `grants`.
- Accepts any member type, including Agent Identity `principal://` and `principalSet://` members. These are
  passed to BigQuery dataset IAM as `iamMember:<member>`.
- Additive only (`*_iam_member`).

## gcp-billing-budget-v0.1.0

New module: a single **Cloud Billing budget** and its threshold rules. The GCP counterpart of `aws/budget`.

- **Inputs:** `billing_account`, `display_name`, `threshold_rules` (required); `amount` *or*
  `use_last_period_amount`, `currency_code`, `calendar_period` (default `MONTH`) / `custom_period`,
  `projects`, `resource_ancestors`, `services`, `label_filter`, `credit_types_treatment` (default
  `INCLUDE_ALL_CREDITS`), `credit_types`, `notification_channel_ids` (max 5), `pubsub_topic`,
  `disable_default_iam_recipients`, `enable_project_level_recipients`, `ownership_scope`.
- **Outputs:** `id`, `name`, `budget_id`, `display_name`, `billing_account`, `threshold_count`.
- **`projects` is validated as `projects/<NUMBER>`.** The API only takes project numbers and its error does
  not say so.
- **A budget that alerts nobody fails at plan time** (default IAM recipients off, no channel, no project
  owner recipient). Pub/Sub does not count — it is a periodic status feed, not an alert.
- **Consumer requirements:** a billing-account role (`roles/billing.costsManager`), and with user ADC a
  provider with `billing_project` + `user_project_override = true`.
- No `labels` input: budgets are not labelable.

## gcp-notification-channels-v0.1.0

New module: Cloud Monitoring **email notification channels**, one per address.

- **Inputs:** `project_id`, `email_addresses` (required); `display_name_prefix`, `description`, `enabled`,
  `labels`.
- **Outputs:** `ids` (ordered like the input — what a budget's `notification_channel_ids` takes),
  `ids_by_email`, `verification_statuses`.
- Email channels need no confirmation, unlike SNS email subscriptions — so a typo is a silent channel.
- `force_delete = false`: destroying a channel still referenced by an alerting policy fails loudly.

## gcp-pubsub-topic-v0.1.0

New module: a **Pub/Sub topic** other principals may publish to, plus optional pull subscriptions. The GCP
counterpart of `aws/sns-topic`.

- **Inputs:** `project_id`, `name` (required); `publisher_members`, `pull_subscriptions`,
  `message_retention_duration`, `kms_key_name`, `labels`.
- **Outputs:** `id`, `name`, `publisher_members`, `subscription_ids`.
- **Why:** Cloud Billing publishes as `billing-budget-alert@system.gserviceaccount.com`; without
  `roles/pubsub.publisher` on the topic nothing is delivered. Grants are additive (`_iam_member`) so the
  module never strips a grant Google added itself.
- Subscriptions default to **never expire** — Google's default deletes one after 31 idle days, which is
  what a quiet alert feed looks like.

## gcp-bigquery-dataset-v0.1.0

New module: a single **BigQuery dataset**.

- **Inputs:** `project_id`, `dataset_id`, `location` (required); `friendly_name`, `description`,
  `default_table_expiration_ms`, `default_partition_expiration_ms`, `delete_contents_on_destroy` (default
  `false`), `kms_key_name`, `iam_members`, `labels`.
- **Outputs:** `id`, `dataset_id`, `project_id`, `location`, `fully_qualified_name`, `self_link`.
- **Access is additive only** and drift on `access` is ignored: the Cloud Billing export adds its own
  service account as dataset OWNER, and an authoritative access list would remove it and stop the export
  silently.
- `location` documents the billing-export consequence: only a multi-region dataset gets the current and
  previous month backfilled.

## aws-redshift-serverless-v0.1.0

Initial release. A Redshift Serverless namespace + workgroup, plus the IAM role Redshift assumes to
`COPY` from S3.

- **Required inputs:** `name`, `subnet_ids`. **Key optional inputs:** `database_name` (default
  `dev`), `admin_username` (default `dbadmin`), `base_capacity` (default 8 RPUs — the minimum),
  `max_capacity`, `s3_read_bucket_arns`, `security_group_ids`, `publicly_accessible` (default
  `false`), `log_exports`, `config_parameters`.
- **The COPY role is owned by this module**, not the consumer. Redshift requires the role to be
  associated with the namespace at creation time, its trust policy is Redshift-specific (it needs
  *both* `redshift.amazonaws.com` and `redshift-serverless.amazonaws.com`), and its permissions
  derive entirely from `s3_read_bucket_arns`. The same reasoning as `ecs-fargate-service` owning its
  execution and task roles. It is set as the namespace default, so a statement can say
  `IAM_ROLE default`.
- **No password anywhere by default.** `manage_admin_password` is enabled unless
  `admin_user_password` is explicitly set, so Redshift creates and rotates the credential secret in
  Secrets Manager — nothing sensitive passes through a variable or into state. The provider declares
  the two as conflicting, so the module omits `manage_admin_password` entirely (passes `null`) when a
  password is supplied rather than setting it `false`.
- **`subnet_ids` is validated to require at least three subnets.** Redshift Serverless rejects fewer
  than three spanning three AZs, and it does so several minutes into an apply. Catching it at plan
  time is the difference between a fast failure and a slow one.
- Naming is validated as lowercase-and-hyphens only; Redshift Serverless rejects uppercase and
  underscores, which is easy to trip over coming from other AWS services.

## aws-kinesis-firehose-v0.1.0

Initial release. A Firehose delivery stream that buffers records to S3, plus the IAM role it assumes
and the CloudWatch log group it reports delivery failures to.

- **Required inputs:** `name`, `destination_bucket_arn`. **Key optional inputs:**
  `source_kinesis_stream_arn` (null = a Direct PUT stream), `prefix`, `error_output_prefix`,
  `buffering_size_mb` (default 5), `buffering_interval_seconds` (default 300),
  `compression_format`, `enable_cloudwatch_logging` (default `true`), `log_retention_in_days`.
- **The delivery role is owned by this module** for the same reason as above: it exists solely to
  serve this delivery stream and its permissions are fully derived from the source stream and
  destination bucket. The S3 statement includes the multipart actions because Firehose uploads
  multipart — a policy with only `PutObject` fails at delivery time, not at apply time.
- **`buffering_interval_seconds` is exported as an output.** On a low-volume stream the size
  threshold is never reached, so the interval alone governs when data lands in S3 and is therefore
  the floor on end-to-end freshness. A consumer comparing a streaming path against a direct
  `PutObject` needs the number to measure the gap rather than guess at it.
- **Logging defaults on.** Without it, a delivery stream that cannot write to its destination fails
  silently — there is no error surfaced to the producer, which keeps succeeding.
- `destination_bucket_arn` is validated to be a *bucket* ARN rather than an object ARN; passing
  `arn:aws:s3:::bucket/*` is the obvious mistake and produces a confusing permissions failure later.

## aws-kinesis-stream-v0.1.0

Initial release. A single Kinesis data stream.

- **Required input:** `name`. **Key optional inputs:** `stream_mode` (default `PROVISIONED`),
  `shard_count` (default 1), `retention_period_hours` (default 24), `encryption_type` (default
  `KMS`), `kms_key_id` (default `alias/aws/kinesis`), `shard_level_metrics`,
  `enforce_consumer_deletion`.
- Owns **only the stream** — no producer/consumer IAM, no downstream delivery. Those are the
  consumer's composition concern, wired from the exported ARN.
- **`shard_count` and `stream_mode` are validated as a pair.** `ON_DEMAND` rejects a shard count and
  `PROVISIONED` requires one; the module fails at plan time instead of during apply.
- Encryption is on by default via the AWS-managed Kinesis key, which carries no extra key charge.
- `shard_level_metrics` is empty by default because each enabled metric bills as a custom CloudWatch
  metric. The docs call out `WriteProvisionedThroughputExceeded` (producer throttling) and
  `IteratorAgeMilliseconds` (consumer lag) as the two worth enabling first.

## aws-eks-v0.2.0

`kubernetes_version` now defaults to **1.36** (was 1.31). No change to the input/output contract.

- **Why now.** 1.31 left standard support on 26 Nov 2025 and its *extended* support ends
  **26 Nov 2026** — after which EKS upgrades the cluster automatically to the oldest still-supported
  version, so the pin stops meaning anything. 1.36 is the newest version on standard support
  (EKS release 2 Jun 2026, standard support until 2 Aug 2027).
- **Standard support at the time of writing:** 1.36, 1.35, 1.34. **Extended support** (billed at a
  higher hourly rate): 1.33, 1.32, 1.31.
- **This is not a safe in-place bump for a running cluster.** EKS upgrades one minor version at a
  time, so an existing 1.31 cluster cannot jump to 1.36 in a single apply. Labs in this catalog are
  built to be destroyed and recreated, which is the intended path; a long-lived cluster has to step
  through 1.32 → 1.33 → 1.34 → 1.35 → 1.36.
- The default is documented as "newest on standard support at the time of release", with a pointer to
  the EKS release calendar, so the next person knows the value is a snapshot rather than a constant.

## gcp-gke-v0.3.0

The node identity is now expressible in Terraform. Previously the module said nothing about it, so
every cluster ran its nodes as the project's Compute Engine default service account.

- **New inputs:** `create_node_service_account` (default `false`), `node_service_account`,
  `node_service_account_id`, `node_service_account_roles`
  (default `["roles/container.defaultNodeServiceAccount"]`).
- **New output:** `node_service_account_email` — null when the cluster falls back to the default
  Compute Engine service account.
- **The failure this fixes.** Google no longer grants `roles/editor` to the Compute Engine default
  service account on new projects, and the
  `iam.automaticIamGrantsForDefaultServiceAccounts` org policy removes it everywhere it is enforced.
  On such a project the default account holds **no roles at all**, so nodes boot, fail to register
  with the control plane, and are deleted again — `NodeController ... DeletingNode ... because it does
  not exist in the cloud provider`. The cluster reports `RUNNING` with a **blank node count** and
  every pod, including `kube-system`, sits `Pending` with `no nodes available to schedule pods`.
  Nothing in the error text mentions IAM; quota, CIDR exhaustion and Autopilot resource ratios all
  look like better suspects and are not the cause. The console's only hint is an advisory to grant
  `roles/container.defaultNodeServiceAccount` to the node service account.
- **Autopilot sets this through `cluster_autoscaling.auto_provisioning_defaults.service_account`**,
  not `node_config` — Autopilot has no node pools to attach an account to, and `node_config`
  conflicts with `enable_autopilot`. The block is emitted only when an account is known, because an
  empty `cluster_autoscaling` block also conflicts with `enable_autopilot`.
- **Ordering matters:** the cluster `depends_on` the role bindings. Created the other way round, the
  first node boots unauthorised and the cluster recovers from a self-inflicted outage.
- **`google_project_iam_member`, not `_binding`** — additive and non-authoritative, so it cannot
  strip other members from the role. This matters because sibling clusters in the same project may
  share the default account.
- **Default is `false`**, which keeps existing consumers byte-identical; a cluster already applied
  from `v0.2.x` does not change until it opts in. The dedicated account is the better posture
  (it is least-privilege and Google's own recommendation), but flipping the default would silently
  re-issue the node identity of every already-deployed cluster on the next apply.
- **The SA is created here rather than composed from `gcp/service-account`** because its lifecycle
  *is* the cluster's — it has no reason to exist without it, and splitting it makes the required role
  grant easy to omit, which is the entire bug. Consumers who want to own the account themselves pass
  `node_service_account` instead.

## gcp-ha-vpn-tunnels-v0.1.0

New module: **phase 3** of an HA VPN peering — the external VPN gateway describing the peer, a
dedicated Cloud Router for BGP, and one tunnel + router interface + BGP peer per tunnel.

- **Consumes** an existing HA VPN gateway (`gcp/ha-vpn-gateway`) rather than creating one, so the
  two-phase ordering a non-Google peering requires stays in the dependency graph.
- **Inputs:** `name`, `project_id`, `region`, `network`, `ha_vpn_gateway`, `peer_gateway_interfaces`,
  `tunnels`, `tunnel_shared_secrets` (required); `bgp_asn` (default 65001), `advertise_all_subnets`
  (default true), `advertised_ip_ranges`, `ike_version` (default 2), `router_name`,
  `keepalive_interval`.
- **Outputs:** `external_gateway_id`/`_name`, `redundancy_type`, `router_name`/`router_id`, `bgp_asn`,
  `tunnel_names`, `tunnel_self_links`, `bgp_peer_names`, `advertised_ip_ranges`.
- **Why pre-shared keys are a separate input:** Terraform **cannot evaluate `for_each` over a
  sensitive value**. The per-tunnel map therefore has to be built from non-sensitive addressing
  (`tunnels`) with the key looked up positionally from a sensitive list (`tunnel_shared_secrets`).
  Folding the keys into `tunnels` reads better and does not plan.
- **`redundancy_type` is derived**, not an input: Google accepts only 1, 2, or 4 peer interfaces, and
  the count already determines the answer. Validation rejects 3 rather than letting the API do it.
- **The trap `advertised_ip_ranges` exists for:** GKE Pods live in a subnet **secondary** range, which
  is not a subnet and so is never covered by `advertise_all_subnets`. GKE also does not masquerade Pod
  traffic to RFC 1918 destinations, so a Pod reaching the peer arrives with its **Pod** address and the
  peer has no return route — a hang, not a refusal. On Autopilot the `ip-masq-agent` ConfigMap is not
  editable, making this the only in-Terraform fix.
- **A dedicated Cloud Router** is created rather than reusing a Cloud NAT router: sharing works, but it
  couples an egress concern to a connectivity one and makes either harder to remove.
- **Cost:** Cloud VPN tunnels are billed hourly from creation, whether or not they establish.

## gcp-ha-vpn-gateway-v0.1.0

New module: a Cloud **HA VPN gateway** — two interfaces, each with a Google-assigned external IPv4
address — and nothing else.

- **Inputs:** `name`, `project_id`, `region`, `network` (required); `stack_type` (default
  `IPV4_ONLY`, the only stack an AWS Site-to-Site VPN peer supports).
- **Outputs:** `id`, `name`, `self_link`, `region`, `interface_ip_addresses` (ordered by interface ID).
- **Why a module for one resource:** peering HA VPN with a non-Google gateway is inherently two-phase —
  each side needs an address the other produces only once it exists. Splitting the gateway from its
  tunnels lets a consumer express `gateway -> peer -> tunnels` with ordinary dependency wiring instead
  of a targeted apply or a two-pass workaround.
- The gateway itself is not billed; only tunnels are.

## aws-site-to-site-vpn-v0.1.0

New module: the **AWS half** of a BGP-routed IPsec VPN to a peer gateway in another network — virtual
private gateway, one customer gateway and one VPN connection **per peer interface**, and VGW route
propagation.

- **Inputs:** `name`, `vpc_id`, `peer_gateway_ip_addresses` (required); `peer_bgp_asn` (default 65001),
  `amazon_side_asn` (default 64512), `route_table_ids`, `static_routes_only` (default false),
  `ike_versions` (default `["ikev2"]`), `tunnel_startup_action` (default `start`),
  `tunnel_inside_cidrs`, `tunnel_preshared_keys` (both optional overrides), `local_ipv4_network_cidr`,
  `remote_ipv4_network_cidr`, `tags`.
- **Outputs:** `vpn_gateway_id`, `amazon_side_asn`, `customer_gateway_ids`, `vpn_connection_ids`,
  `tunnel_outside_addresses`, and `tunnels` — the full per-tunnel description a peer is configured
  from (outside address, the link-local `/30`, both inside addresses, both ASNs, the pre-shared key).
- **`tunnels` is sensitive as a whole** because it carries pre-shared keys; `tunnel_outside_addresses`
  stays non-sensitive so connectivity can be diagnosed without unredacting anything.
- **One connection per peer interface, not one in total.** A Google Cloud HA VPN gateway's two
  interfaces each source traffic from their **own** address, and AWS accepts traffic only from the
  address its customer gateway names — so a single connection cannot serve both. AWS then builds two
  tunnels per connection; an HA VPN peer uses `tunnel_index == 1` of each and the second stays `DOWN`,
  which is expected rather than a fault.
- **`route_table_ids` is the input that is easy to miss.** Omit it and the tunnels establish, BGP
  exchanges routes, and traffic still fails — presenting as a one-way network rather than a missing
  route. It is the module's job to make that step nameable.
- **`amazon_side_asn` is set explicitly** rather than left to AWS's default, so the peer's BGP
  neighbour ASN is deterministic instead of discovered after the fact.
- **`cgw_inside_address_cidr`** is emitted alongside the bare address because a peer router interface
  is configured with address **and** mask while AWS returns them separately. The prefix is read from
  the tunnel's inside CIDR, not hardcoded to `/30`.
- **Cost:** a VPN connection is billed hourly from creation, whether or not its tunnels are up.

## aws-cost-data-export-v0.2.0

Fixes an apply-time failure on every CUR 2.0 export, and adds an optional **`billing_view_arn`** input.
Backward compatible in contract; **not** in behaviour, because v0.1.0 could not complete an apply.

- **The bug:** AWS injects a `BILLING_VIEW_ARN` entry into the table configuration it stores, while the
  provider compares `table_configurations` exactly. An apply that did not send the key therefore failed:

  ```
  Provider produced inconsistent result after apply
  .export[0].data_query[0].table_configurations["COST_AND_USAGE_REPORT"]:
  new element "BILLING_VIEW_ARN" has appeared.
  ```

  The export is created *before* that check runs, so the failure left a real export in the account plus a
  tainted plan — the worst shape of failure, since it looks like nothing worked.
- **The fix:** resolve the account's PRIMARY billing view with the `aws_billing_views` data source and send
  `BILLING_VIEW_ARN` in the table configuration, so config and API response agree. Applied to the
  billing-view-scoped tables only (CUR 2.0, FOCUS 1.0, FOCUS 1.2); the recommendation and carbon-emissions
  tables are untouched. A consumer-supplied `BILLING_VIEW_ARN` in `table_configurations` still wins.
- **New input:** `billing_view_arn` (default null = discover PRIMARY). Set it to export an AWS Billing
  Conductor pro-forma view rather than the real bill. Validated against the billing view ARN pattern.
- **New output:** `billing_view_arn` — the view actually used; null for tables that are not billing-view
  scoped.
- **New permission requirement:** `billing:ListBillingViews`.
- **Provider constraint raised** to `>= 6.0` for the `aws_billing_views` data source.
- **Why discovered rather than constructed:** the ARN could be assembled from partition and account id, but
  that hardcodes a format AWS owns. The data source is parameterless, so it costs nothing in purity.

## aws-cost-anomaly-detection-v0.2.0

Adds a **`monitor_arns`** field to `subscriptions` so alerts can be attached to monitors this module does
not manage, and makes `monitors` optional (default `{}`). Backward compatible: an existing consumer that
declares monitors and omits `monitor_arns` behaves exactly as before.

- **Why:** AWS allows exactly **one** AWS-managed monitor for AWS services
  [per account](https://docs.aws.amazon.com/cost-management/latest/userguide/management-limits.html), and
  creates it for you when Cost Anomaly Detection is enabled. v0.1.0 could only *create* monitors, so on any
  real account the obvious configuration — a `DIMENSIONAL`/`SERVICE` monitor — failed with
  `ValidationException: Limit exceeded on dimensional spend monitor creation`. The fix is not a quota
  increase but a change of ownership model: the managed monitor is account infrastructure AWS owns, while
  the subscriptions (who is told, at what threshold, how often) are the consumer's.
- **New field:** `subscriptions[*].monitor_arns` (list of ARNs). Unioned with the ARNs resolved from
  `monitor_keys`. When both are empty the subscription still covers every monitor in `monitors`; setting
  either means "exactly what I listed", so the implicit "all" never silently joins an explicit list.
- **Changed default:** `monitors` now defaults to `{}`, and a monitor's `monitor_type` defaults to `CUSTOM`
  rather than `DIMENSIONAL` — customer-managed monitors are capped at 500 per account, so they compose;
  dimensional ones do not. `monitor_dimension` no longer defaults to `SERVICE`, since it only applies to
  DIMENSIONAL monitors and defaulting it invited exactly the failure above.
- **New precondition:** a subscription covering no monitors at all fails at plan time. That becomes the
  natural mistake once `monitors` can be empty — declare subscriptions, forget to say what they watch.
- **New validations, both AWS quotas:** at most 1 SNS topic and 10 email recipients per subscription. Fan
  out from the topic, not the subscription.
- **New output:** `subscription_monitor_arns` — every monitor ARN each subscription covers, managed and
  adopted alike.
- **Example/test:** `examples/basic` now creates a `CUSTOM` monitor scoped to the caller's own account
  instead of a `DIMENSIONAL`/`SERVICE` one, so the Terratest passes on an account that already has the
  managed monitor — which is to say, on any account.

## aws-cost-data-export-v0.1.0

New module: an **AWS Data Exports** export (CUR 2.0 by default) delivered to an existing S3 bucket.

- **Why:** budgets and anomaly detection alert on aggregates — they say *that* spend moved, never which
  resource moved it. The export is the line-item record that answers the follow-up, and it is **not
  retroactive**: turn it on today and you get data from today forward. That property is what makes it a
  foundation concern rather than something to add when a report is requested.
- **Why a module for one resource:** the resource is the easy half. Data Exports writes as the service
  principal `bcm-data-exports.amazonaws.com` conditioned on the creating account, and AWS refuses to
  create the export at all when that bucket-policy grant is missing — surfacing only a generic "Invalid
  bucket". The module owns the policy alongside the export, which also settles ownership, since S3
  permits one policy per bucket.
- **Inputs:** `export_name`, `s3_bucket`, `s3_region` (required); `s3_prefix`, `table`
  (CUR 2.0 / FOCUS 1.0 / FOCUS 1.2 / cost optimization recommendations / carbon emissions),
  `table_configurations`, `columns`, `query_statement`, `format`, `compression`, `overwrite`,
  `manage_bucket_policy`, `source_account_id`, `tags`.
- **Outputs:** `export_arn`, `export_name`, `s3_uri`, `query_statement` and `table_configurations` (the
  *resolved* values, so a surprising schema is diagnosable), `required_bucket_policy_json`,
  `bucket_policy_managed`.
- **Defaults:** hourly with resource IDs, Parquet, `OVERWRITE_REPORT`. Granularity not captured cannot be
  recovered later, whereas an export that is too large is one lifecycle rule away from being fine.
- **Does not create the bucket** — compose with `aws/s3-bucket`, which already owns a hardened baseline
  and lifecycle rules. The bucket must be dedicated to exports.
- **Region asymmetry:** the Data Exports control plane is `us-east-1`-only (the calling unit needs a
  `us-east-1` provider); the destination bucket can live anywhere, hence `s3_region` as an input.

## aws-cost-allocation-v0.1.0

New module: the **allocation layer** — cost allocation tag activation (`aws_ce_cost_allocation_tag`) and
cost category definitions (`aws_ce_cost_category`).

- **Why:** budgets and anomaly detection can only ever report that an *account* overspent. Allocation
  metadata is what turns that into a team, an environment, or a product. Both halves answer the same
  question — whose spend is this? — so they sit in one module.
- **Why in a foundation:** both are effectively one-way. Tag activation is not retroactive (AWS offers a
  separate manual backfill), and a cost category applies from its effective month onward. Adding this
  late does not cost effort, it costs a permanent hole in the history you most want to explain.
- **Inputs:** `active_cost_allocation_tag_keys` (default `[]`), `cost_categories` (rules matching on a
  tag key or a Cost Explorer dimension, with `default_value` and `effective_start`), `tags`.
- **Outputs:** `active_cost_allocation_tag_keys`, `cost_category_arns`, `cost_category_names`,
  `cost_category_effective_starts`.
- **Gotcha the input encodes:** AWS only accepts activation for tag keys it has already discovered on a
  real resource (up to 24h after first use, then up to another 24h to take effect), so listing a
  brand-new key makes `apply` fail. Hence the empty default rather than something helpful-looking. In an
  organization, activation is management-account-only.

## aws-cost-anomaly-detection-v0.1.0

New module: **AWS Cost Anomaly Detection** monitors and alert subscriptions.

- **Why:** the complement to `aws/budget`, not a substitute. A budget compares spend to a number you
  chose; anomaly detection compares it to a model of your own history, catching the shape of problem a
  limit cannot — a service quietly costing ten times last week's while the monthly total still sits under
  budget. It is also free.
- **Both halves in one module** because neither works alone: a monitor with no subscription detects
  anomalies nobody sees, and a subscription must reference a monitor ARN to exist. Subscriptions name
  monitors by their **key** in `monitors`, so consumers never handle ARNs.
- **Inputs:** `monitors` (DIMENSIONAL with `monitor_dimension`, or CUSTOM with `monitor_specification`),
  `subscriptions` (`frequency`, `monitor_keys` — empty means all, `email_subscribers`, `sns_topic_arns`,
  `absolute_impact_threshold`, `percentage_impact_threshold`, `threshold_combinator`), `tags`.
- **Outputs:** `monitor_arns`, `monitor_names`, `subscription_arns`, `subscription_names`,
  `subscription_monitor_keys` (the resolved coverage, so a subscription that watches nothing is visible).
- **Validation encodes AWS's channel rule:** `IMMEDIATE` is delivered only via SNS, `DAILY`/`WEEKLY` only
  by email. The wrong pairing is rejected at plan time instead of producing a subscription that can never
  deliver. A threshold is required — there is no sensible default dollar figure a module can pick.

## aws-budget-v0.1.0

New module: a single **AWS Budget** and the notification thresholds attached to it.

- **Singular by design.** One module instance is one budget. A budget is a self-contained decision — this
  limit, over this period, on this slice of spend, telling these people — which makes it the right unit to
  plan, version and destroy on its own. A consumer wanting several instantiates the module several times,
  and each keeps its own diff, state and blast radius.
- **Inputs:** `name`, `limit_amount`, `notifications` (required); `budget_type`, `limit_unit`, `time_unit`,
  `time_period_start`/`_end`, `cost_filters`, `cost_types`, `subscriber_email_addresses`,
  `subscriber_sns_topic_arns`, `tags`.
- **Outputs:** `arn`, `id`, `name`, `notification_count`.
- **`notifications` is required and validated non-empty.** A budget without one is invisible and AWS
  creates it happily. Subscribers fall back to the budget-level channel, so it is declared once rather than
  per threshold; a threshold that still resolves to **no** subscriber fails at plan time, because that is a
  guardrail you would only discover was mute when the alert never arrived.
- **Excludes budget actions** (`aws_budgets_budget_action`) on purpose: enforcement needs an IAM role plus
  either an IAM policy target or an SCP (Organizations-only), and it is a different concern from
  measurement. Folding it in would hide real blast radius behind an innocuous-looking input.

## aws-sns-topic-v0.1.0

New module: an SNS topic that **AWS services can publish to**, plus optional email subscribers.

- **Why:** creating a topic is trivial; the resource policy is what goes wrong. AWS Budgets and Cost
  Anomaly Detection publish as their **service principal**, not as your IAM identity, so they need an
  explicit statement in the topic policy — and when it is missing the publish is denied *silently*. No
  error surfaces anywhere; the alert simply never arrives.
- **Inputs:** `name` (required); `display_name`, `kms_master_key_id`, `allowed_service_principals`,
  `restrict_service_publish_to_source_account`, `include_default_owner_statement`, `topic_policy` (raw
  JSON escape hatch), `email_subscribers`, `tags`.
- **Outputs:** `arn`, `name`, `id`, `policy_managed`, `email_subscription_arns`.
- **`include_default_owner_statement` defaults to `true`** because attaching any topic policy replaces the
  AWS default — without it you would grant the service and lock out yourself.
- **Documented traps:** email subscriptions need human confirmation and sit at `PendingConfirmation`
  until then; `alias/aws/sns` cannot be used for service publishers (its key policy is not editable, and
  messages are dropped without error); `restrict_service_publish_to_source_account` is off by default
  because a service that does not populate `aws:SourceAccount` would be silently denied — Budgets
  documents support for it, Cost Anomaly Detection does not.
- **Email only, for now.** Other protocols get added when a second consumer needs them (rule of three).

## aws-s3-bucket-v0.3.0

Adds an optional **`lifecycle_rules`** input and a matching `lifecycle_rule_ids` output. Backward
compatible — the input defaults to `[]`, in which case no lifecycle configuration resource is created at
all and existing buckets are untouched.

- **Why:** any bucket that accumulates data on a schedule (cost/usage exports, logs, build artefacts)
  grows without bound, and "keep everything forever" then becomes a cost decision nobody made
  deliberately. The module could not express retention at all.
- **New input:** `lifecycle_rules` — a list of `{ id, enabled, prefix, expiration_days,
  noncurrent_version_expiration_days, abort_incomplete_multipart_upload_days, transitions }`. Validated
  for unique ids, at least one effective action per rule (a rule that does nothing is rejected), and
  known transition storage classes.
- **New resource:** `aws_s3_bucket_lifecycle_configuration.this`, count-gated on the input. Every rule
  emits a `filter` block even with no prefix (empty prefix = whole bucket) — the provider requires a
  filter or prefix per rule, and omitting it means a deprecation warning plus perpetual diffs.
- **New output:** `lifecycle_rule_ids`.
- **Worth knowing:** `abort_incomplete_multipart_upload_days` cleans up failed multipart uploads, which
  are billed but invisible in the console. Set it on any bucket that receives large objects.
- **Tests:** `TestS3BucketBasic` now applies a rule (tier at 30d, expire at 90d, abort at 7d) and asserts
  the module wired it rather than silently dropping it.

## gcp-iap-access-v0.2.0

Adds an optional **`cors_allow_http_options`** input to the `gcp/iap-access` module so IAP can let
CORS preflight requests through. Backward compatible — the input defaults to `null`, in which case no
IAP settings resource is created at all and existing IAP configuration is left untouched.

- **Why:** a browser sends the CORS preflight `OPTIONS` **without credentials** by design. With IAP in
  front of an API on a different origin than the calling app, IAP rejects that preflight, so the
  browser never issues the real request — which presents as a hang, not a 401. `allow_http_options`
  exempts `OPTIONS` from IAP authorization while still authorizing the actual request, so the gate is
  not bypassed.
- **New input:** `cors_allow_http_options` (bool, nullable, default `null`). `true` = OPTIONS skip
  authorization, `false` = IAP authorizes them normally, `null` = module manages no IAP settings.
- **New resource:** `google_iap_settings.this`, count-gated on that input, with
  `access_settings.cors_settings.allow_http_options`. Its `name` is pinned to the SAME scope as the
  IAM grants — `projects/<project>/iap_web` project-wide, or
  `projects/<project>/iap_web/compute/services/<backend_service>` when `backend_service` is set — so
  access and settings can't drift onto different scopes.
- **New outputs:** `settings_resource_name` (null when unmanaged), `cors_allow_http_options`.
- **Scope note:** this module now covers both halves of IAP for a scope — *who* may pass
  (IAM members) and *how the gate behaves* (settings). Settings are strictly opt-in so the module's
  previous single-purpose behaviour is what you get by default.
- **Tests:** `TestIapAccessBasic` now asserts the managed settings scope; new
  `TestIapAccessSettingsUnmanaged` asserts no settings resource when the input is null.

## gcp-cloud-dns-v0.4.0

Adds a **`record_sets`** input to the `gcp/cloud-dns` module so a zone can hold more than one record
type at the same name. Backward compatible — `record_sets` defaults to `{}` and the existing `records`
input is unchanged.

- **Why:** `records` is keyed by record NAME, which caps it at one record per name. Any real apex needs
  several at once — a live zone typically has `A` (site), `MX` (mail) and `TXT` (SPF + domain
  verification) all on the bare domain. The module simply could not describe such a zone.
- **New input:** `record_sets` — a map keyed by an arbitrary caller LABEL, with the name in the value:
  `{ name (relative to dns_name, "" = apex), type, ttl = 300, rrdatas }`. Validated non-empty `rrdatas`
  and rejects names with a trailing dot (they are relative, not absolute).
- **New resource:** `google_dns_record_set.sets`, expanded against `dns_name` exactly as `records` is.
- **Guidance:** prefer `record_sets` for new zones; `records` stays for existing consumers.
  `validation_records` is unchanged and remains the input for computed, ABSOLUTE names (Certificate
  Manager DNS authorizations).

## gcp-cloud-sql-postgres-v0.3.0

Adds the **durability and availability** half of the `gcp/cloud-sql-postgres` contract — HA,
disk sizing, backups/PITR, a maintenance window, and cross-region read replicas. Backward
compatible: every new input defaults to the module's previous behaviour (single-zone, no backups,
provider-default disk, unmanaged maintenance, no replicas).

- **New inputs:** `availability_type` (`ZONAL`/`REGIONAL`, default `ZONAL` — `REGIONAL` adds a
  synchronous standby in a second zone with automatic failover); `disk_size`, `disk_type`,
  `disk_autoresize`, `disk_autoresize_limit` (all default null → provider default);
  `backup_configuration` (optional object: `enabled`, `start_time` UTC `HH:MM`, `location` for
  off-region backup storage, `point_in_time_recovery_enabled`, `transaction_log_retention_days`,
  `retained_backups`, `retention_unit` — default null creates no backup config at all, as before);
  `maintenance_window` (optional `{day, hour, update_track}`); `read_replicas` (map of suffix →
  `{region, tier?, availability_type?, disk_*?, user_labels?}`, default `{}`).
- **Behaviour:** `settings.availability_type` is no longer hardcoded to `ZONAL`. Each entry in
  `read_replicas` creates a `google_sql_database_instance` named `<name>-<key>` with
  `master_instance_name` pointing at the primary, private-IP only on the same VPC, and
  `cloudsql.iam_authentication` on so IAM auth survives a promotion. Replicas carry no
  `backup_configuration` (Cloud SQL rejects it on a replica) and no `google_sql_user` resources —
  users replicate from the primary. Replicas inherit the primary's tier/disk settings unless they
  override them.
- **New outputs:** `availability_type`, `replica_instance_names`, `replica_connection_names`,
  `replica_private_ip_addresses`.
- **RPO note (documented in the README):** `REGIONAL` is synchronous, so zonal-failure RPO is zero.
  Cloud SQL has no synchronous cross-region option — a cross-region replica is asynchronous, so
  regional-outage RPO is the replication lag (seconds), not zero. Promotion
  (`gcloud sql instances promote-replica`) is a deliberate operator action, not a Terraform one.

## gcp-compute-engine-v0.2.0

Extends the `gcp/compute-engine` module so it can serve as a real host (e.g. a DB migration jump
host) on a custom VPC — backward compatible (all new inputs default to the previous behaviour: named
`default` network, no subnetwork, no public IP, no tags/labels/metadata/startup script, default
service account).

- **New inputs:** `subnetwork` (self link/name — required for custom-mode VPCs; takes precedence over
  `network`); `enable_public_ip` (adds an ephemeral external IP; default false); `tags` (network
  tags for firewall targeting); `labels`; `metadata`; `startup_script` (first-boot script, e.g. to
  install packages); `service_account_email` + `service_account_scopes` (attach a SA; default leaves
  the project default compute SA).
- **New outputs:** `name`, `zone`, `public_ip` (null when no public IP).

## gcp-vpc-v0.2.0

Adds an optional **IAP SSH firewall rule** and an optional **static Cloud NAT egress IP** to the
`gcp/vpc` module — backward compatible (nothing new is created unless enabled).

- **IAP SSH:** `iap_ssh_enabled` (bool, default false) + `iap_ssh_target_tags` (list, default `[]`,
  validated non-empty when enabled). When enabled, creates a firewall allowing `tcp/22` from Google's
  IAP TCP-forwarding range (`35.235.240.0/20`) to instances carrying those tags — so an operator can
  `gcloud compute ssh --tunnel-through-iap` to a host with no public SSH exposure.
- **Static NAT egress IP:** `nat_reserve_static_ip` (bool, default false). When set (with
  `create_nat`), reserves a regional `google_compute_address` and switches Cloud NAT to `MANUAL_ONLY`
  using it, giving a stable egress address that an external system (e.g. a database in another cloud)
  can allowlist for traffic from instances that have no public IP. New output `nat_ip_addresses`
  (the reserved IP(s), or `[]`).

## aws-rds-postgres-v0.1.0

New **`aws/rds-postgres`** module — a single managed PostgreSQL instance on Amazon RDS, plus the
subnet group, security group, and (opt-in) parameter group one instance always needs. The migration
*source* for the `aws-gcp/rds-to-cloudsql-postgres` lab.

- **Owns only** the instance + subnet group + security group + optional parameter group. Not the
  VPC, extra databases, roles, or schemas (consumer/application concerns).
- **Inputs:** `name`, `vpc_id`, `subnet_ids`, `master_password` (required, sensitive); `engine_version`
  (default `16`), `instance_class` (default `db.t4g.micro`), `allocated_storage`/`max_allocated_storage`,
  `storage_type`/`storage_encrypted`, `db_name`, `master_username`, `port`, `publicly_accessible`
  (default false), `allowed_cidr_blocks`, `multi_az`, `parameter_group_family`, `parameters`
  (list of `{name,value,apply_method}` — e.g. `rds.force_ssl`, `rds.logical_replication`),
  `backup_retention_period`, `deletion_protection`, `skip_final_snapshot`, `apply_immediately`,
  `auto_minor_version_upgrade`, `performance_insights_enabled`, `tags`.
- **Security shape:** private by default (`publicly_accessible=false`); a lab exposes it via public
  subnets + a narrow `allowed_cidr_blocks` /32 + `rds.force_ssl=1`. Per-CIDR ingress uses the modern
  `aws_vpc_security_group_ingress_rule` resources. Storage encrypted by default.
- **Outputs:** `id`, `arn`, `resource_id`, `address`, `endpoint`, `port`, `db_name`,
  `master_username`, `security_group_id`, `parameter_group_name`.
- Ships `examples/basic/` (VPC + public, SSL-enforced instance) and a `TestRDSPostgresBasic` Terratest.

## gcp-cloud-sql-postgres-v0.2.0

Adds **password authentication** and **operator reachability** to the `gcp/cloud-sql-postgres`
module — backward compatible (all new inputs default to the previous private-IP-only, IAM-auth
behaviour).

- **New inputs:** `enable_public_ip` (bool, default false — adds a public endpoint alongside the
  private IP); `authorized_networks` (list of `{name,value}` CIDR allowlist for the public IP,
  default `[]`); `ssl_mode` (optional — `ENCRYPTED_ONLY` etc., default null/provider-default);
  `admin_password` (optional, sensitive — sets the built-in `postgres` user's password so
  password-auth restores can run as `postgres`).
- **Behaviour:** `ip_configuration.ipv4_enabled` now tracks `enable_public_ip`; a `google_sql_user`
  for `postgres` is created only when `admin_password` is set (with `deletion_policy = "ABANDON"`, so
  teardown doesn't fail trying to `DROP ROLE postgres` once it owns objects — the instance deletion
  removes it); `authorized_networks` and `ssl_mode` are threaded into `ip_configuration`. Existing
  consumers (no new inputs) are unchanged.
- **New output:** `public_ip_address` (null when `enable_public_ip` is false).

## gcp-argocd-v0.1.0

New **`gcp/argocd`** module — installs **Argo CD** onto an existing (GKE) cluster from the community
`argo-cd` Helm chart and optionally **bootstraps GitOps** with a single root **app-of-apps**
`Application` (via the `argocd-apps` chart) that points Argo CD at a Git path it then self-manages.

- **Owns only Helm releases.** Declares the `helm` provider requirement but never configures it —
  the consumer points the provider at the target cluster (module purity).
- **Inputs:** `chart_version`, `server_domain` (required); `namespace` (default `argocd`),
  `release_name`, `high_availability` (redis-ha + replicas; needs ≥3 nodes), `server_insecure`
  (default `true` — TLS terminated upstream), `server_service_annotations` (e.g. the
  `cloud.google.com/neg` annotation for container-native GKE ingress), `labels`, `helm_values`
  (raw-YAML escape hatch), and the bootstrap set: `bootstrap_enabled` (default `true`),
  `argocd_apps_chart_version`, `bootstrap_app_name`, `bootstrap_repo_url`, `bootstrap_path`,
  `bootstrap_target_revision`, `bootstrap_helm_parameters` (thread the env-specific hostname into the
  GitOps-rendered manifests), `bootstrap_auto_sync`.
- **Ingress is delivered via GitOps, not Terraform.** The Argo CD `Ingress` / `ManagedCertificate` /
  `FrontendConfig` are synced from the bootstrap path so Argo CD manages its own front door, and the
  module avoids `kubernetes_manifest` dry-runs against CRDs that only exist post-install.
- **Outputs:** `namespace`, `release_name`, `chart_version`, `server_service_name`,
  `initial_admin_secret_name`, `bootstrap_application_name`.
- Ships `examples/basic/` (installs onto an existing cluster, no bootstrap) and a skip-guarded
  `TestArgoCDBasic` Terratest (targets a pre-existing sandbox cluster).

## gcp-host-project-v0.1.0

New **`gcp/host-project`** module — a GCP project nominated as a Shared VPC **host**. It is the base
`gcp/project` (project + API enablement) plus a single `google_compute_shared_vpc_host_project`,
packaged separately so "this project is a host" needs no conditional.

- **Inputs:** `name`, `project_id`, `folder_id` (required); `billing_account`, `labels`,
  `activate_apis` (default `["compute.googleapis.com"]`, validated to include it), `deletion_policy`.
- **Resources:** `google_project`, `google_project_service` (per API), and
  `google_compute_shared_vpc_host_project` (depends on the Compute API).
- **Outputs:** `project_id`, `project_number`, `name`, `host_project_id`.
- Org-level module (like `gcp/project`/`gcp/folder`), so it ships no `examples/`/Terratest; enabling
  a host requires `roles/compute.xpnAdmin`.

## gcp-service-project-v0.1.0

New **`gcp/service-project`** module — a GCP project attached to a Shared VPC host as a **service**
project. Base `gcp/project` plus a single `google_compute_shared_vpc_service_project`; the project
attaches **itself** to the host so the dependency graph stays acyclic.

- **Inputs:** `name`, `project_id`, `folder_id`, `shared_vpc_host_project_id` (required, validated);
  `billing_account`, `labels`, `activate_apis` (default `["compute.googleapis.com"]`),
  `deletion_policy`.
- **Resources:** `google_project`, `google_project_service` (per API), and
  `google_compute_shared_vpc_service_project` (depends on the Compute API).
- **Outputs:** `project_id`, `project_number`, `name`, `host_project_id`.

## gcp-shared-vpc-iam-v0.1.0

New **`gcp/shared-vpc-iam`** module — the IAM unit that lets a GKE **service** project use a **host**
project's subnetwork, mirroring the `gcp/workload-iam` pattern (pure producers + one IAM home).

- **Inputs:** `host_project_id`, `service_project_number` (the project *number*, validated digits),
  `region`, `subnetwork` (required); `grant_host_service_agent_user` (default `true`).
- **Resources:** subnet-scoped `roles/compute.networkUser` (`google_compute_subnetwork_iam_member`)
  for the service project's `cloudservices` and `container-engine-robot` agents, and
  `roles/container.hostServiceAgentUser` on the host project for the GKE agent.
- **Outputs:** `gke_service_agent`, `google_apis_service_agent`, `network_user_members`.
- Least privilege: `networkUser` is granted on the specific subnet, not the host project. Apply the
  service project (which enables the Container API) before this unit so the GKE agent exists.

## aws-lambda-v0.3.0

Adds **Lambda Function URL** and **layer** support to the `aws/lambda` module — backward compatible
(both are opt-in; existing functions are unchanged).

- **New inputs:** `layers` (list of layer ARNs, default `[]` — e.g. a Pillow layer);
  `create_function_url` (bool, default `false`); `function_url_authorization_type` (`NONE` |
  `AWS_IAM`, default `NONE`); `function_url_cors` (optional CORS object, default `null`).
- **Behaviour when `create_function_url = true`:** the module creates an `aws_lambda_function_url`
  (with the optional CORS block), and — when auth is `NONE` — the `aws_lambda_permission`
  (`lambda:InvokeFunctionUrl`, principal `*`, `function_url_auth_type = NONE`) that public access
  requires.
- **New output:** `function_url` (the HTTPS endpoint, or `null` when not created).

## aws-s3-bucket-v0.2.0

Adds optional **CORS rules** to the `aws/s3-bucket` module — backward compatible (no CORS
configuration is created when the new input is unset).

- **New input:** `cors_rules` (list of CORS-rule objects, default `[]`). When non-empty the module
  creates an `aws_s3_bucket_cors_configuration`. Each rule sets `allowed_methods` and
  `allowed_origins` (required) plus optional `allowed_headers`, `expose_headers`, and
  `max_age_seconds`. Typically needed so a browser can PUT directly to a presigned upload URL.

## aws-dynamodb-v0.1.0

New **`aws/dynamodb`** module — a single DynamoDB table.

- On-demand (`PAY_PER_REQUEST`) by default; `PROVISIONED` with `read_capacity`/`write_capacity`
  supported and validated. Inputs: `name`, `hash_key`(+type), optional `range_key`(+type),
  `billing_mode`, `point_in_time_recovery_enabled`, `deletion_protection_enabled`, `tags`.
- Owns only the table (no IAM) — consumers grant item access via the `arn` output. Outputs: `name`,
  `arn`, `id`, `stream_arn`. Ships with `examples/basic/` and a `TestDynamoDBBasic` Terratest.

## aws-alb-v0.3.0

Adds **first-class Lambda target support** to the `aws/alb` module — backward compatible
(instance/ip target groups are unchanged).

- **Behaviour when a target group sets `target_type = "lambda"`:** the target group is created
  without `port`/`protocol`/`vpc_id` and without an HTTP health check (all invalid for Lambda
  targets); the module creates an `aws_lambda_permission` granting
  `elasticloadbalancing.amazonaws.com` permission to invoke the function, and registers the function
  (passed as the single `target_ids` entry, its ARN) with the group. Point the listener at it via
  `default_target_group_key` or a listener rule as usual.
- **New `target_groups` field:** `lambda_multi_value_headers_enabled` (default `false`) — send
  headers and query-string parameters to the function as multi-value maps. Ignored for non-lambda
  groups.
- **Contract change (non-breaking):** `target_groups[*].port` is now optional (it is required only
  for instance/ip groups, enforced by validation), and `target_type` is validated against
  `instance | ip | lambda`.
- **Example/test:** new `examples/lambda/` (ALB fronting a Lambda) and a `TestALBLambdaTarget`
  Terratest.

## aws-lambda-v0.2.0

Adds an **`ignore_code_changes`** input to the `aws/lambda` module — backward compatible (default
`false` preserves the existing Terraform-owns-code behaviour).

- **New input:** `ignore_code_changes` (bool, default `false`). When `true`, Terraform creates the
  function from the initial `filename` once and then ignores `filename`/`source_code_hash` on later
  applies, so an external deployer (a CI pipeline running `aws lambda update-function-code`) owns
  code rollouts without Terraform reverting them — the Lambda analogue of an ECS service that ignores
  task-definition changes. Configuration (runtime, memory, environment, role) stays
  Terraform-managed either way.
- **Implementation:** selected between two count-gated `aws_lambda_function` resources (one with a
  `lifecycle.ignore_changes` on the code) because `lifecycle` blocks can't be driven by a variable —
  the same pattern the `ecs-fargate-service` module uses for `ignore_task_definition_changes`.
  Outputs are unchanged and resolve through whichever variant is active.
- **Test:** new `TestLambdaIgnoreCodeChanges` Terratest applying the `ignore_code_changes = true`
  variant.

## aws-alb-v0.2.0

Adds **optional HTTPS termination** to the `aws/alb` module — backward compatible (plain-HTTP
behaviour is unchanged when the new inputs are unset).

- **New inputs:** `certificate_arn` (ACM cert ARN; when set, the module adds an HTTPS listener and
  turns the HTTP listener into a 301 redirect to HTTPS), `https_listener_port` (default `443`),
  `ssl_policy` (default `ELBSecurityPolicy-TLS13-1-2-2021-06`).
- **Behaviour when `certificate_arn` is set:** an `aws_lb_listener` on `https_listener_port`
  terminates TLS with the certificate; the port-`80` listener becomes a permanent redirect to HTTPS;
  listener rules and the default action attach to the HTTPS listener; the module-created security
  group also opens the HTTPS port.
- **New output:** `https_listener_arn` (null when no certificate is supplied).

## aws-ecs-fargate-service-v0.1.0

Initial release of the `aws/ecs-fargate-service` module: a Fargate service plus everything one
containerised workload needs — task definition, service, execution + task IAM roles, a CloudWatch log
group, and an optional task security group. Wire it behind an ALB via `target_group_arn`.

- **Inputs:** `name` (required, validated), `cluster_arn` (required), `container_image` (required),
  `container_name` (default `app`), `container_port` (default `8080`), `cpu`/`memory` (Fargate combo,
  default 256/512), `cpu_architecture` (validated enum, default `X86_64`), `desired_count`,
  `subnet_ids` (required), `assign_public_ip`, `vpc_id` (required only when creating the SG —
  cross-variable validated), `security_group_ids` / `create_security_group` /
  `ingress_security_group_ids`, `target_group_arn` (optional — no LB when null),
  `health_check_grace_period_seconds`, `environment`, `execution_policy_arns` / `task_policy_arns`,
  `log_retention_in_days`, `enable_execute_command`, `ignore_task_definition_changes` (default true),
  `tags`.
- **Deployment ownership:** by default the service ignores `task_definition` and `desired_count`
  changes so an external CI deployer owns rolling deployments (registers new task-def revisions)
  without Terraform reverting the image. Implemented as two count-gated service resources because
  `lifecycle.ignore_changes` cannot be dynamic. Set the flag false for full Terraform management.
- **IAM (owned by the module):** an execution role with `AmazonECSTaskExecutionRolePolicy` (pull
  image, write logs) plus extra `execution_policy_arns`, and a separate task role for the app with
  `task_policy_arns`.
- **Outputs:** `service_name`, `service_id`, `task_definition_arn`, `task_definition_family`,
  `container_name`, `container_port`, `execution_role_arn`, `task_role_arn`, `security_group_id`,
  `log_group_name`.

## aws-ecs-cluster-v0.1.0

Initial release of the `aws/ecs-cluster` module: a serverless (Fargate) ECS cluster and its capacity
providers — the grouping that services and tasks run in.

- **Inputs:** `name` (required, validated), `enable_container_insights` (default false),
  `capacity_providers` (validated subset of `FARGATE`/`FARGATE_SPOT`, default both),
  `default_capacity_provider` (default `FARGATE`), `tags`.
- **Resources (owned by the module):** one `aws_ecs_cluster` and an
  `aws_ecs_cluster_capacity_providers` with a default strategy.
- **Outputs:** `cluster_arn`, `cluster_name`, `cluster_id`.

## aws-ecr-v0.1.0

Initial release of the `aws/ecr` module: a single ECR repository to store an application's images —
the AWS analogue of a `gcp/artifact-registry` repo.

- **Inputs:** `name` (required, validated), `image_tag_mutability` (validated enum, default
  `MUTABLE`), `scan_on_push` (default true), `force_delete` (default false),
  `untagged_image_expiry_days` (optional — attaches a lifecycle policy expiring untagged images),
  `tags`.
- **Security baseline (owned by the module):** encryption at rest (`AES256`) and scan-on-push. Access
  (push/pull) is left to IAM — scope a CI role to the repo's ARN.
- **Outputs:** `repository_url`, `arn`, `name`, `registry_id`.

## aws-acm-certificate-v0.1.0

Initial release of the `aws/acm-certificate` module: a public, DNS-validated ACM certificate whose
validation records are written into a Route 53 hosted zone the caller owns, blocking until the
certificate is ISSUED.

- **Inputs:** `domain_name` (required, validated, wildcard allowed), `subject_alternative_names`
  (default empty), `hosted_zone_id` (required — the zone to validate in), `validation_record_ttl`
  (default 60), `key_algorithm` (optional), `tags`.
- **Resources (owned by the module):** one `aws_acm_certificate` (DNS validation,
  `create_before_destroy`), a deduped `aws_route53_record` per validation option, and an
  `aws_acm_certificate_validation` that waits for issuance.
- **Outputs:** `certificate_arn` (from the validation resource, so reading it guarantees the cert is
  ready), `domain_name`, `status`, `validation_record_fqdns`.

## aws-route53-v0.1.0

Initial release of the `aws/route53` module: a single Route 53 hosted zone (public or private) plus
its records — the AWS analogue of `gcp/cloud-dns`.

- **Inputs:** `name` (required, validated domain), `visibility` (required, `public`/`private`),
  `vpc_associations` (required non-empty for private zones, must be empty for public — validated),
  `records` (map keyed by name relative to the zone; `""` = apex; each entry sets
  `type`/`ttl`/`records`), `validation_records` (map keyed by a stable caller label for
  computed-name ACM DNS-validation CNAMEs — keeps `for_each` plan-time-known), `delegate_to_parent_zone`
  (optional object `zone_id`/`ttl` that writes this zone's `NS` record into a parent zone for
  reproducible subdomain delegation), `comment`, `force_destroy`, `tags`.
- **Resources (owned by the module):** one `aws_route53_zone`, one `aws_route53_record` per entry in
  `records`, per-entry `validation_records`, and an optional `NS` delegation record.
- **Outputs:** `zone_id`, `zone_arn`, `name`, `name_servers`, `record_fqdns`,
  `validation_record_fqdns`, `delegation_record_name`.

## aws-lambda-v0.1.0

Initial release of the `aws/lambda` module: a Lambda function plus its execution role, with optional
VPC attachment and a retention-managed CloudWatch log group.

- **Inputs:** `name` (required, validated), `filename` (required — path to the deployment zip,
  hashed for `source_code_hash`), `handler` (default `bootstrap`), `runtime` (default
  `provided.al2023`), `architecture` (validated enum, default `x86_64`), `memory_size` (validated),
  `timeout` (validated), `environment_variables`, `vpc_config` (optional object of
  `subnet_ids`/`security_group_ids`), `additional_policy_arns`, `inline_policies`,
  `log_retention_in_days` (default 14), `tags`.
- **Execution role (owned by the module):** always attaches `AWSLambdaBasicExecutionRole`; when
  `vpc_config` is set, also attaches `AWSLambdaVPCAccessExecutionRole` so the function can manage the
  ENIs it needs to reach private VPC resources. Extra grants via `additional_policy_arns` /
  `inline_policies`.
- **Outputs:** `function_name`, `function_arn`, `invoke_arn`, `role_arn`, `role_name`,
  `log_group_name`.

## aws-security-group-v0.1.0

Initial release of the `aws/security-group` module: a single VPC security group with
consumer-supplied ingress/egress rules and first-class security-group-to-security-group references.

- **Inputs:** `name` (required, validated), `vpc_id` (required), `description`, `ingress_rules`
  (list — per rule `from_port`/`to_port`/`protocol` plus exactly one of `cidr_blocks` or
  `source_security_group_id`, validated; empty by default = no inbound), `egress_rules` (same shape;
  defaults to a single allow-all rule), `tags`.
- **Rule model (owned by the module):** rules are managed with the current best-practice
  `aws_vpc_security_group_ingress_rule` / `aws_vpc_security_group_egress_rule` resources (one CIDR or
  one referenced SG per rule) rather than legacy inline blocks; a rule with multiple `cidr_blocks` is
  expanded to one rule resource per CIDR.
- **Outputs:** `id`, `arn`, `name`.

## aws-alb-v0.1.0

Initial release of the `aws/alb` module: an Application Load Balancer with an HTTP listener, target
groups, and path- and host-based routing rules.

- **Inputs:** `name` (required, validated), `vpc_id` (required), `subnet_ids` (required, ≥2 AZs),
  `target_groups` (required map — port/protocol/target\_type/target\_ids/health-check settings per
  group), `listener_rules` (map — priority + target\_group\_key + path\_patterns and/or host\_headers,
  validated to require at least one matcher), `default_target_group_key`, `internal`,
  `enable_deletion_protection`, `listener_port`, `security_group_ids` / `create_security_group` /
  `ingress_cidr_blocks`, `tags`.
- **Routing:** listener evaluates rules by ascending priority and forwards to the matched target
  group; unmatched requests forward to `default_target_group_key` or, when null, get a fixed `404`.
- **Security group:** optionally created by the module (inbound on `listener_port` from
  `ingress_cidr_blocks`, all egress), or supply your own via `security_group_ids`.
- **Outputs:** `arn`, `dns_name`, `zone_id`, `security_group_id`, `target_group_arns`,
  `target_group_names`, `listener_arn`.

## aws-cloudfront-s3-v0.1.0

Initial release of the `aws/cloudfront-s3` module: a CloudFront distribution that fronts one or more
**private** S3 buckets and routes requests to them by path pattern, using Origin Access Control (OAC)
so the buckets stay fully private.

- **Inputs:** `name` (required, validated), `origins` (required map — per-origin
  `domain_name`/`origin_path`, keyed by logical origin id), `default_origin_key` (required),
  `ordered_cache_behaviors` (list of `path_pattern` -> `origin_key`, first match wins),
  `cache_policy_id` (optional — managed/custom cache policy applied to every behavior; defaults to
  the managed CachingOptimized policy, set to CachingDisabled to bypass caching),
  `default_root_object` (default `index.html`), `price_class` (validated enum, default
  `PriceClass_100`), `comment`, `tags`.
- **Access model (owned by the module):** one shared Origin Access Control (`always` sign, `sigv4`)
  wired to every S3 origin; viewer requests redirected to HTTPS; `GET`/`HEAD` only with the managed
  CachingOptimized policy on the default `*.cloudfront.net` certificate. The module does **not** own
  the buckets or their policies — the consumer grants `s3:GetObject` to the `cloudfront.amazonaws.com`
  principal scoped by `AWS:SourceArn = distribution_arn`.
- **Outputs:** `distribution_id`, `distribution_arn`, `domain_name`, `hosted_zone_id`,
  `origin_access_control_id`.

## aws-autoscaling-group-v0.1.0

Initial release of the `aws/autoscaling-group` module: an EC2 Auto Scaling group fronted by a
launch template, with a single CPU target-tracking scaling policy.

- **Inputs:** `name` (required, validated), `ami_id` (required, validated), `subnet_ids` (required),
  `instance_type`, `iam_instance_profile`, `vpc_security_group_ids`, `associate_public_ip_address`,
  `user_data`, `root_volume_size`, `min_size` / `max_size` / `desired_capacity`,
  `target_cpu_utilization`, `estimated_instance_warmup`, `health_check_type` /
  `health_check_grace_period`, `tags`.
- **Scaling:** `TargetTrackingScaling` on the `ASGAverageCPUUtilization` predefined metric — AWS
  manages the underlying CloudWatch alarms; the consumer only sets a CPU target.
- **Security baseline (owned by the module):** IMDSv2 required and an encrypted `gp3` root volume on
  the launch template.
- **Outputs:** `autoscaling_group_name`, `autoscaling_group_arn`, `launch_template_id`,
  `launch_template_latest_version`, `scaling_policy_arn`.

## aws-s3-bucket-v0.1.0

Initial release of the `aws/s3-bucket` module: a single, hardened-by-default S3 bucket.

- **Inputs:** `bucket_name` (required, validated), `force_destroy` (bool, default `false`),
  `bucket_policy` (optional JSON string — attached via `aws_s3_bucket_policy` when set, mirroring the
  raw passthrough style of `iam-instance-profile`), `tags`.
- **Security baseline (owned by the module):** all public access blocked, server-side encryption
  (SSE-S3 / `AES256`) on by default, and object ownership `BucketOwnerEnforced` (ACLs disabled).
- **Outputs:** `bucket` (name/id), `arn`.
