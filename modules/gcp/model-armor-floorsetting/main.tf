# Model Armor floor setting: the minimum content-safety filters for a project, folder or organization.
#
# At project scope it can also be *enforced* on integrated services without any application code:
#   - AI_PLATFORM       — every Gemini call made through Agent Platform (Vertex AI) is screened;
#   - GOOGLE_MCP_SERVER — every call to a Google-managed remote MCP server (BigQuery, Cloud SQL, ...) is.
# That is what makes it a guardrail: an agent can't opt out of it by forgetting a callback.
#
# There is exactly one floor setting per parent; it is a singleton the API never deletes. Terraform takes it
# over, and destroy does not switch it off. To remove the guardrail, apply with `enforce = false` first.
locals {
  is_project = startswith(var.parent, "projects/")

  integrated_services = local.is_project ? compact([
    var.ai_platform == null ? "" : "AI_PLATFORM",
    var.google_mcp_servers == null ? "" : "GOOGLE_MCP_SERVER",
  ]) : []
}

resource "google_model_armor_floorsetting" "this" {
  parent   = var.parent
  location = "global"

  enable_floor_setting_enforcement = var.enforce
  integrated_services              = local.integrated_services

  filter_config {
    dynamic "rai_settings" {
      for_each = length(var.rai_filters) == 0 ? [] : [var.rai_filters]
      content {
        dynamic "rai_filters" {
          for_each = rai_settings.value
          content {
            filter_type      = rai_filters.key
            confidence_level = rai_filters.value
          }
        }
      }
    }

    sdp_settings {
      basic_config {
        filter_enforcement = var.sensitive_data_basic ? "ENABLED" : "DISABLED"
      }
    }

    pi_and_jailbreak_filter_settings {
      filter_enforcement = var.prompt_injection == null ? "DISABLED" : "ENABLED"
      confidence_level   = var.prompt_injection == null ? null : var.prompt_injection.confidence_level
    }

    malicious_uri_filter_settings {
      filter_enforcement = var.malicious_uri_filter ? "ENABLED" : "DISABLED"
    }
  }

  dynamic "ai_platform_floor_setting" {
    for_each = local.is_project && var.ai_platform != null ? [var.ai_platform] : []
    content {
      # Exactly one of the two may be set.
      inspect_and_block    = ai_platform_floor_setting.value.mode == "INSPECT_AND_BLOCK" ? true : null
      inspect_only         = ai_platform_floor_setting.value.mode == "INSPECT_ONLY" ? true : null
      enable_cloud_logging = ai_platform_floor_setting.value.cloud_logging
    }
  }

  dynamic "google_mcp_server_floor_setting" {
    for_each = local.is_project && var.google_mcp_servers != null ? [var.google_mcp_servers] : []
    content {
      # Exactly one of the two may be set.
      inspect_and_block    = google_mcp_server_floor_setting.value.mode == "INSPECT_AND_BLOCK" ? true : null
      inspect_only         = google_mcp_server_floor_setting.value.mode == "INSPECT_ONLY" ? true : null
      enable_cloud_logging = google_mcp_server_floor_setting.value.cloud_logging
    }
  }

  floor_setting_metadata {
    multi_language_detection {
      enable_multi_language_detection = var.multi_language_detection
    }
  }
}
