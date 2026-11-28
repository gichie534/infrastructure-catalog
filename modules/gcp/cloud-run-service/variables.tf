variable "project_id" {
  description = "Project to deploy the service in (run.googleapis.com must be enabled)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6 to 30 characters, contain only lowercase letters, numbers, and hyphens, start with a letter, and not end with a hyphen."
  }
}

variable "region" {
  description = "Cloud Run region, e.g. us-central1."
  type        = string
  nullable    = false
}

variable "name" {
  description = "Service name (lowercase letters, digits and hyphens; max 49 characters)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z]([a-z0-9-]{0,47}[a-z0-9])?$", var.name))
    error_message = "name must start with a letter, use lowercase letters, digits and hyphens, end with a letter or digit, and be at most 49 characters."
  }
}

variable "service_account_email" {
  description = "Runtime service account. Always pass a dedicated one; the default compute service account is project Editor."
  type        = string
  nullable    = false
}

variable "bootstrap_image" {
  description = <<-EOT
    Image used ONLY when the service is first created. After that the deploy pipeline owns the image
    (`gcloud run deploy --image ...`) and Terraform ignores it, so `apply` never rolls a release back.
    The default is Google's public hello-world container, which listens on $PORT.
  EOT
  type        = string
  nullable    = false
  default     = "us-docker.pkg.dev/cloudrun/container/hello"
}

variable "env" {
  description = "Plain environment variables. Put secrets in Secret Manager and read them at runtime instead."
  type        = map(string)
  nullable    = false
  default     = {}
}

variable "ingress" {
  description = "Who can reach the service over the network: INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_ONLY or INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER."
  type        = string
  nullable    = false
  default     = "INGRESS_TRAFFIC_ALL"

  validation {
    condition     = contains(["INGRESS_TRAFFIC_ALL", "INGRESS_TRAFFIC_INTERNAL_ONLY", "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"], var.ingress)
    error_message = "ingress must be INGRESS_TRAFFIC_ALL, INGRESS_TRAFFIC_INTERNAL_ONLY or INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER."
  }
}

variable "allow_unauthenticated" {
  description = <<-EOT
    Turn off the Cloud Run IAM invoker check (`invoker_iam_disabled`). Needed for callers that can't present a
    Google identity token, such as Slack or GitHub webhooks — the application must then authenticate requests
    itself (e.g. verify a signature). Unlike granting allUsers, this works under domain-restricted sharing.
  EOT
  type        = bool
  nullable    = false
  default     = false
}

variable "invoker_members" {
  description = "Principals granted roles/run.invoker on the service, as stable label => IAM member (e.g. a Pub/Sub push service account)."
  type        = map(string)
  nullable    = false
  default     = {}

  validation {
    condition     = alltrue([for m in values(var.invoker_members) : can(regex("^(serviceAccount|user|group|domain|principal|principalSet):.+$", m))])
    error_message = "invoker_members values must be IAM member strings such as serviceAccount:<email>."
  }
}

variable "min_instances" {
  description = "Minimum instances (0 = scale to zero)."
  type        = number
  nullable    = false
  default     = 0
}

variable "max_instances" {
  description = "Maximum instances."
  type        = number
  nullable    = false
  default     = 3
}

variable "cpu" {
  description = "CPU limit per instance, e.g. \"1\"."
  type        = string
  nullable    = false
  default     = "1"
}

variable "memory" {
  description = "Memory limit per instance, e.g. \"512Mi\"."
  type        = string
  nullable    = false
  default     = "512Mi"
}

variable "cpu_idle" {
  description = "Throttle CPU outside requests (request-based billing). Set false only for background work after the response is sent."
  type        = bool
  nullable    = false
  default     = true
}

variable "concurrency" {
  description = "Maximum concurrent requests per instance."
  type        = number
  nullable    = false
  default     = 40
}

variable "timeout" {
  description = "Request timeout, e.g. \"300s\" (max \"3600s\")."
  type        = string
  nullable    = false
  default     = "300s"

  validation {
    condition     = can(regex("^[0-9]+s$", var.timeout))
    error_message = "timeout must be a duration in seconds, e.g. \"300s\"."
  }
}

variable "deletion_protection" {
  description = "Block `terraform destroy` of the service. Labs and tests set false."
  type        = bool
  nullable    = false
  default     = true
}

variable "labels" {
  description = "Labels applied to the service."
  type        = map(string)
  nullable    = false
  default     = {}
}
