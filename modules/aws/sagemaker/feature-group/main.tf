# Amazon SageMaker Feature Store group storing engineered ML features for training (offline S3 +
# Glue catalog) and optional low-latency inference (online store).

resource "aws_sagemaker_feature_group" "this" {
  feature_group_name             = var.name
  description                    = var.description
  record_identifier_feature_name = var.record_identifier_feature_name
  event_time_feature_name        = var.event_time_feature_name
  role_arn                       = var.role_arn

  dynamic "feature_definition" {
    for_each = var.features
    content {
      feature_name = feature_definition.value.name
      feature_type = feature_definition.value.type
    }
  }

  dynamic "offline_store_config" {
    for_each = var.offline_store_s3_uri != null ? [var.offline_store_s3_uri] : []
    content {
      disable_glue_table_creation = var.disable_glue_table_creation

      s3_storage_config {
        s3_uri     = offline_store_config.value
        kms_key_id = var.offline_store_kms_key_id
      }
    }
  }

  dynamic "online_store_config" {
    for_each = var.enable_online_store ? [1] : []
    content {
      enable_online_store = true
    }
  }

  tags = var.tags
}
