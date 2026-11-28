# An Agent Runtime instance (API resource: reasoningEngines) with its own Agent Identity, created as a
# "shell": identity, Memory Bank settings and who may invoke it, but no agent code.
#
# Why no code here: the agent identity principal is derived from the reasoning engine ID. Re-creating the
# engine mints a NEW principal and silently drops every IAM grant made to the old one. So the engine must be
# long-lived, while the code changes on every release. Terraform owns the long-lived part; a deploy pipeline
# ships code with the SDK (`client.runtimes.update`), and every code update becomes an immutable *revision*
# of the same engine. The fields the pipeline owns are listed in `ignore_changes` below, so `terraform apply`
# never rolls code back.
#
# The pipeline also owns everything in spec.deployment_spec (scaling, env, Agent Gateway binding): the API
# rejects a deployment_spec on an engine that has no code yet ("Can't create Reasoning Engine with
# spec.deployment_spec when neither spec.package_spec nor spec.deployment_source exists"), so those fields can
# only be set together with, or after, the first code deployment.

resource "google_vertex_ai_reasoning_engine" "this" {
  project      = var.project_id
  region       = var.region
  display_name = var.display_name
  description  = var.description
  labels       = var.labels

  # FORCE also removes child resources (sessions, memories, revisions); without it a used agent can't be
  # destroyed.
  deletion_policy = var.force_destroy ? "FORCE" : null

  spec {
    # A per-agent SPIFFE identity instead of a service account. Its principal is exported below.
    identity_type = "AGENT_IDENTITY"
  }

  dynamic "context_spec" {
    for_each = var.memory_bank == null ? [] : [var.memory_bank]
    content {
      memory_bank_config {
        disable_memory_revisions = context_spec.value.disable_memory_revisions

        dynamic "ttl_config" {
          for_each = context_spec.value.default_ttl == null ? [] : [context_spec.value.default_ttl]
          content {
            default_ttl = ttl_config.value
          }
        }

        dynamic "customization_configs" {
          for_each = length(context_spec.value.managed_topics) + length(context_spec.value.custom_topics) > 0 ? [context_spec.value] : []
          content {
            dynamic "memory_topics" {
              for_each = customization_configs.value.managed_topics
              content {
                managed_memory_topic {
                  managed_topic_enum = memory_topics.value
                }
              }
            }
            dynamic "memory_topics" {
              for_each = customization_configs.value.custom_topics
              content {
                custom_memory_topic {
                  label       = memory_topics.key
                  description = memory_topics.value
                }
              }
            }
          }
        }
      }
    }
  }

  lifecycle {
    # Owned by the deploy pipeline: code, entrypoint, and the whole deployment_spec. See the header comment.
    ignore_changes = [
      spec[0].agent_framework,
      spec[0].class_methods,
      spec[0].source_code_spec,
      spec[0].package_spec,
      spec[0].container_spec,
      spec[0].deployment_spec,
    ]
  }
}

locals {
  engine_id     = element(split("/", google_vertex_ai_reasoning_engine.this.id), length(split("/", google_vertex_ai_reasoning_engine.this.id)) - 1)
  resource_name = "projects/${var.project_id}/locations/${var.region}/reasoningEngines/${local.engine_id}"

  # effective_identity looks like
  #   agents.global.org-<ORG_ID>.system.id.goog/resources/aiplatform/projects/<NUMBER>/locations/<REGION>/reasoningEngines/<ID>
  # (trust domain `agents.global.proj-<NUMBER>.system.id.goog` for projects without an organization).
  effective_identity = google_vertex_ai_reasoning_engine.this.spec[0].effective_identity
  trust_domain       = split("/", local.effective_identity)[0]
  project_number     = regex("/projects/([0-9]+)/", local.effective_identity)[0]
}

# Who may call the agent. Scoped to this engine, not the project.
resource "google_vertex_ai_reasoning_engine_iam_member" "invoker" {
  for_each = var.invoker_members

  project          = var.project_id
  region           = var.region
  reasoning_engine = google_vertex_ai_reasoning_engine.this.name
  role             = var.invoker_role
  member           = each.value
}
