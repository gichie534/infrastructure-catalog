terraform {
  # 1.5 for `optional()` attribute defaults in object variables.
  required_version = "~> 1.5"

  required_providers {
    google = {
      source = "hashicorp/google"
      # invoker_iam_disabled on google_cloud_run_v2_service.
      version = "~> 8.12"
    }
  }
}
