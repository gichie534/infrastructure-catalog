terraform {
  # 1.5 for `optional()` attribute defaults in object variables.
  required_version = "~> 1.5"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.12"
    }
  }
}
