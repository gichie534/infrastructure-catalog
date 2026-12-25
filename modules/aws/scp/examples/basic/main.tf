provider "aws" {
  region = var.region
}

variable "region" {
  description = "AWS region to call the global Organizations endpoint from."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Name for the example SCP."
  type        = string
}

variable "target_id" {
  description = "OU ID (ou-...) or member account ID (12 digits) to attach the example SCP to."
  type        = string
}

module "scp" {
  source = "../../"

  name        = var.name
  description = "Example guardrail SCP denying organizations:LeaveOrganization."
  target_ids  = [var.target_id]

  policy_json = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "DenyLeaveOrganization"
        Effect   = "Deny"
        Action   = ["organizations:LeaveOrganization"]
        Resource = "*"
      }
    ]
  })

  tags = {
    Environment = "example"
    ManagedBy   = "terraform"
  }
}

output "id" {
  description = "ID of the created Service Control Policy."
  value       = module.scp.id
}

output "arn" {
  description = "ARN of the created Service Control Policy."
  value       = module.scp.arn
}

output "name" {
  description = "Name of the created Service Control Policy."
  value       = module.scp.name
}

output "target_ids" {
  description = "Attached target IDs."
  value       = module.scp.target_ids
}
