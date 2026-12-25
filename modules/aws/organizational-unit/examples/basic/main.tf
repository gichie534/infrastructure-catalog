provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region to call the global Organizations endpoint from."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Name of the example Organizational Unit."
  type        = string
}

variable "parent_id" {
  description = "Organization root ID (r-...) or parent OU ID (ou-...) to create the example OU under."
  type        = string
}

module "ou" {
  source = "../../"

  name      = var.name
  parent_id = var.parent_id

  tags = {
    Environment = "example"
    ManagedBy   = "terraform"
  }
}

output "id" {
  description = "ID of the created Organizational Unit."
  value       = module.ou.id
}

output "arn" {
  description = "ARN of the created Organizational Unit."
  value       = module.ou.arn
}

output "name" {
  description = "Name of the created Organizational Unit."
  value       = module.ou.name
}
