variable "project_id" {
  description = "Project that holds the project-level grants and owns the referenced resources."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "project_id must be 6 to 30 characters, contain only lowercase letters, numbers, and hyphens, start with a letter, and not end with a hyphen."
  }
}

variable "member" {
  description = <<-EOT
    The single IAM member every grant in this module goes to, e.g.
    `principal://agents.global.org-123.system.id.goog/resources/aiplatform/projects/456/locations/us-central1/reasoningEngines/789`
    (an Agent Identity), `principalSet://...` (a set of agents) or `serviceAccount:<email>`.
  EOT
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(serviceAccount|user|group|domain|principal|principalSet):.+$", var.member))
    error_message = "member must be an IAM member string such as serviceAccount:<email> or principal://..."
  }
}

variable "project_roles" {
  description = "Project-level roles. Keep these to roles that are harmless project-wide (quota, logging, job execution); put data access on the resources below."
  type        = set(string)
  nullable    = false
  default     = []

  validation {
    condition     = alltrue([for r in var.project_roles : startswith(r, "roles/") || startswith(r, "projects/")])
    error_message = "project_roles entries must be role names like roles/bigquery.jobUser or custom roles like projects/<p>/roles/<id>."
  }
}

variable "bucket_roles" {
  description = "Bucket-level grants keyed by a stable label: `{ docs = { bucket = \"my-bucket\", role = \"roles/storage.objectViewer\" } }`."
  type = map(object({
    bucket = string
    role   = string
  }))
  nullable = false
  default  = {}
}

variable "bigquery_dataset_roles" {
  description = "Dataset-level grants keyed by a stable label: `{ analytics = { dataset_id = \"analytics\", role = \"roles/bigquery.dataViewer\" } }`. The dataset must be in project_id."
  type = map(object({
    dataset_id = string
    role       = string
  }))
  nullable = false
  default  = {}
}

variable "secret_roles" {
  description = "Grants on global (auto-replicated) Secret Manager secrets keyed by a stable label: `{ token = { secret_id = \"slack-bot-token\", role = \"roles/secretmanager.secretAccessor\" } }`."
  type = map(object({
    secret_id = string
    role      = optional(string, "roles/secretmanager.secretAccessor")
  }))
  nullable = false
  default  = {}
}

variable "service_account_roles" {
  description = <<-EOT
    Grants ON service accounts keyed by a stable label, typically to let the member impersonate one:
    `{ crm_reader = { service_account = "projects/<p>/serviceAccounts/<email>" } }` grants
    roles/iam.serviceAccountTokenCreator (mint short-lived access tokens for that account, no key).
    `service_account` is the account's resource name (the service-account module's `name` output).
  EOT
  type = map(object({
    service_account = string
    role            = optional(string, "roles/iam.serviceAccountTokenCreator")
  }))
  nullable = false
  default  = {}

  validation {
    condition     = alltrue([for g in values(var.service_account_roles) : can(regex("^projects/[^/]+/serviceAccounts/[^/]+$", g.service_account))])
    error_message = "service_account must be a resource name like projects/<project>/serviceAccounts/<email or unique id>."
  }
}

variable "pubsub_topic_roles" {
  description = "Topic-level grants keyed by a stable label: `{ events = { topic = \"slack-events\", role = \"roles/pubsub.publisher\" } }`."
  type = map(object({
    topic = string
    role  = string
  }))
  nullable = false
  default  = {}
}
