terraform {
  required_version = ">= 1.5"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.0"
    }
  }
}

# Reads CLOUDFLARE_API_TOKEN from the environment.
provider "cloudflare" {}

variable "zone_name" {
  description = "Existing Cloudflare zone name to create the example TXT record in."
  type        = string
}

variable "record_name" {
  description = "Relative record name for the example TXT record."
  type        = string
  default     = "_terraform-example"
}

module "dns_records" {
  source = "../../"

  zone_name = var.zone_name

  records = {
    example-txt = {
      name    = var.record_name
      type    = "TXT"
      content = "\"managed-by=terraform-example\""
      ttl     = 300
      comment = "Example record created by infrastructure-catalog"
    }
  }
}

output "zone_id" {
  description = "Resolved Cloudflare Zone ID."
  value       = module.dns_records.zone_id
}

output "record_ids" {
  description = "Created Cloudflare DNS record IDs."
  value       = module.dns_records.record_ids
}

output "record_names" {
  description = "Normalized Cloudflare DNS record names."
  value       = module.dns_records.record_names
}
