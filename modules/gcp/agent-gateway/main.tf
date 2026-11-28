# A Google-managed Agent Gateway in Agent-to-Anywhere (egress) mode: the policy enforcement point for every
# outbound call an Agent Runtime agent makes — model calls, platform APIs, MCP tools.
#
# The pieces:
#   1. the gateway itself, pointed at the project's regional Agent Registry;
#   2. an IAP authorization extension + authorization policy attached to the gateway. Without the policy the
#      gateway is default-deny and blocks everything;
#   3. Agent Registry entries for every destination the agent may reach (endpoints and MCP servers);
#   4. an IAM unified access policy granting the agent identities `iap.resources.egressViaIAP` to registered
#      destinations only, bound to the project.
#
# Binding an agent to the gateway happens on the agent (gcp/agent-runtime `agent_gateway.egress`).
#
# PREVIEW: Agent Gateway requires early-access enrollment, and the organization must not enforce
# constraints/iam.managed.disableAccessPolicyBindings. Start in dry_run.
locals {
  registry = coalesce(var.registry, "//agentregistry.googleapis.com/projects/${var.project_id}/locations/${var.region}")
}

resource "google_network_services_agent_gateway" "this" {
  project  = var.project_id
  location = var.region
  name     = var.name
  labels   = var.labels

  google_managed {
    governed_access_path = "AGENT_TO_ANYWHERE"
  }

  registries = [local.registry]
}

resource "google_network_services_authz_extension" "iap" {
  project  = var.project_id
  location = var.region
  name     = "${var.name}-iap"
  labels   = var.labels

  service   = "iap.googleapis.com"
  timeout   = "1s"
  fail_open = false

  metadata = merge(
    { iapPolicyVersion = "V2" },
    var.dry_run ? { iamEnforcementMode = "DRY_RUN" } : {},
  )
}

resource "google_network_security_authz_policy" "iap" {
  project        = var.project_id
  location       = var.region
  name           = "${var.name}-iap"
  labels         = var.labels
  policy_profile = "REQUEST_AUTHZ"
  action         = "CUSTOM"

  target {
    resources = [google_network_services_agent_gateway.this.id]
  }

  custom_provider {
    authz_extension {
      resources = [google_network_services_authz_extension.iap.id]
    }
  }
}

resource "google_agent_registry_service" "endpoint" {
  for_each = var.endpoints

  project      = var.project_id
  location     = var.region
  service_id   = each.key
  display_name = coalesce(each.value.display_name, each.key)

  endpoint_spec {
    type = "NO_SPEC"
  }

  interfaces {
    url              = each.value.url
    protocol_binding = each.value.protocol_binding
  }
}

resource "google_agent_registry_service" "mcp" {
  for_each = var.mcp_servers

  project      = var.project_id
  location     = var.region
  service_id   = each.key
  display_name = coalesce(each.value.display_name, each.key)

  mcp_server_spec {
    type = "NO_SPEC"
  }

  interfaces {
    url              = each.value.url
    protocol_binding = "JSONRPC"
  }
}

# Agents may leave through the gateway only towards destinations registered above.
resource "google_iam_project_access_policy" "egress" {
  project          = var.project_id
  location         = "global"
  access_policy_id = "${var.name}-egress"
  display_name     = "Agent egress via ${var.name} to registered destinations"

  details {
    rules {
      description = "Allow agent egress to destinations registered in Agent Registry"
      effect      = "ALLOW"
      principals  = var.egress_principals

      operation {
        permissions = ["iap.googleapis.com/resources.egressViaIAP"]
      }

      conditions {
        service    = "iap.googleapis.com"
        expression = "destination.is_registered == true"
      }
    }
  }
}

resource "google_iam_projects_policy_binding" "egress" {
  project           = var.project_id
  location          = "global"
  policy_binding_id = "${var.name}-egress"
  policy_kind       = "ACCESS"
  policy            = "projects/${var.project_id}/locations/global/accessPolicies/${google_iam_project_access_policy.egress.access_policy_id}"

  target {
    resource = "//cloudresourcemanager.googleapis.com/projects/${var.project_id}"
  }
}
