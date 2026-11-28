terraform {
  # 1.5 for `optional()` attribute defaults in object variables.
  required_version = "~> 1.5"

  required_providers {
    google = {
      source = "hashicorp/google"
      # Agent Gateway, Agent Registry and IAM unified access policies landed in the 8.x GA provider.
      version = "~> 8.12"
    }
  }
}
