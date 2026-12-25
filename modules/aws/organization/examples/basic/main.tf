provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region to call the global Organizations endpoint from."
  type        = string
  default     = "us-east-1"
}

module "organization" {
  source = "../../"

  feature_set          = "ALL"
  enabled_policy_types = ["SERVICE_CONTROL_POLICY"]

  aws_service_access_principals = [
    "cloudtrail.amazonaws.com",
    "config.amazonaws.com",
    "sso.amazonaws.com",
  ]
}

output "id" {
  description = "Organization ID."
  value       = module.organization.id
}

output "root_id" {
  description = "Organization root ID."
  value       = module.organization.root_id
}

output "master_account_id" {
  description = "Management account ID."
  value       = module.organization.master_account_id
}
