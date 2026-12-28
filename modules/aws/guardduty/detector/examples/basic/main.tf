provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region for the example (must not already have a GuardDuty detector enabled)."
  type        = string
  default     = "us-east-1"
}

module "guardduty" {
  source = "../../"

  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"
  enable_s3_logs               = true

  tags = {
    Environment = "example"
  }
}

output "detector_id" {
  value = module.guardduty.detector_id
}

output "detector_arn" {
  value = module.guardduty.arn
}
