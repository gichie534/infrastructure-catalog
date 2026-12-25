provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region to call the global Organizations endpoint from."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Display name of the example member account."
  type        = string
}

variable "email" {
  description = "Unique root email address for the example member account."
  type        = string
}

variable "parent_id" {
  description = "Parent OU ID (ou-...) or root ID (r-...) for the example member account."
  type        = string
}

module "account" {
  source = "../../"

  name              = var.name
  email             = var.email
  parent_id         = var.parent_id
  close_on_deletion = true

  tags = {
    Environment = "example"
    ManagedBy   = "terraform"
  }
}

output "id" {
  description = "12-digit ID of the created member account."
  value       = module.account.id
}

output "arn" {
  description = "ARN of the created member account."
  value       = module.account.arn
}

output "management_access_role_arn" {
  description = "ARN of the management-trusted execution role in the member account."
  value       = module.account.management_access_role_arn
}
