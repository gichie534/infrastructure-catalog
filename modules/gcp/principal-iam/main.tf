# Everything ONE principal may touch, in one place.
#
# Producer modules (gcs, bigquery-dataset, secret-manager, pubsub-topic) create resources and grant nothing,
# so the access policy of a workload is not scattered across them. This module is the consumer side: given a
# member — a service account, an Agent Identity `principal://...`, or a `principalSet://...` — it grants
# project roles plus resource-scoped roles on buckets, datasets, secrets, topics and service accounts (the
# last one is how a principal is allowed to impersonate a service account).
#
# Every grant is additive (`*_iam_member`), so it never removes access that something else granted.
resource "google_project_iam_member" "this" {
  for_each = var.project_roles

  project = var.project_id
  role    = each.value
  member  = var.member
}

resource "google_storage_bucket_iam_member" "this" {
  for_each = var.bucket_roles

  bucket = each.value.bucket
  role   = each.value.role
  member = var.member
}

# BigQuery dataset "IAM" is the dataset's access list underneath. The provider maps user:, serviceAccount:,
# group: and domain: members onto its typed fields and rejects anything else, including principal:// and
# principalSet://. The access list's untyped `iamMember` field takes such members; the provider writes to it
# when the member is prefixed with `iamMember:` and reads it back with the same prefix, so there's no drift.
locals {
  bigquery_member = can(regex("^principal(Set)?://", var.member)) ? "iamMember:${var.member}" : var.member
}

resource "google_bigquery_dataset_iam_member" "this" {
  for_each = var.bigquery_dataset_roles

  project    = var.project_id
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = local.bigquery_member
}

resource "google_secret_manager_secret_iam_member" "this" {
  for_each = var.secret_roles

  project   = var.project_id
  secret_id = each.value.secret_id
  role      = each.value.role
  member    = var.member
}

resource "google_service_account_iam_member" "this" {
  for_each = var.service_account_roles

  service_account_id = each.value.service_account
  role               = each.value.role
  member             = var.member
}

resource "google_pubsub_topic_iam_member" "this" {
  for_each = var.pubsub_topic_roles

  project = var.project_id
  topic   = each.value.topic
  role    = each.value.role
  member  = var.member
}
