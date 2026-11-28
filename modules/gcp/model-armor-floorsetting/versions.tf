terraform {
  # 1.5 for `optional()` attribute defaults in object variables.
  required_version = "~> 1.5"

  required_providers {
    google = {
      source = "hashicorp/google"
      # google_mcp_server_floor_setting / ai_platform_floor_setting blocks.
      version = "~> 8.12"
    }
  }
}
