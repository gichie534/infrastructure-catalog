# Regional AWS Config configuration recorder, S3 delivery channel, IAM service role, and
# parameterized AWS Managed Config Rules.
#
# AWS Config allows only one configuration recorder and delivery channel per account and region.
# Consumers in shared accounts should gate this module behind an opt-in flag.

data "aws_iam_policy_document" "config_assume" {
  statement {
    sid     = "AllowConfigAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["config.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "config" {
  name               = "${var.name}-config-role"
  assume_role_policy = data.aws_iam_policy_document.config_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "config_managed" {
  role       = aws_iam_role.config.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWS_ConfigRole"
}

data "aws_iam_policy_document" "config_s3" {
  statement {
    sid       = "AllowBucketCheck"
    actions   = ["s3:GetBucketAcl", "s3:ListBucket"]
    resources = [var.delivery_bucket_arn]
  }

  statement {
    sid       = "AllowConfigSnapshotWrite"
    actions   = ["s3:PutObject"]
    resources = ["${var.delivery_bucket_arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }
}

resource "aws_iam_role_policy" "config_s3" {
  name   = "config-s3-delivery"
  role   = aws_iam_role.config.id
  policy = data.aws_iam_policy_document.config_s3.json
}

resource "aws_config_configuration_recorder" "this" {
  name     = var.name
  role_arn = aws_iam_role.config.arn

  recording_group {
    all_supported                 = var.record_all_supported
    include_global_resource_types = var.record_all_supported ? var.include_global_resource_types : false
    resource_types                = var.record_all_supported ? null : var.resource_types
  }

  depends_on = [aws_iam_role_policy_attachment.config_managed]
}

resource "aws_config_delivery_channel" "this" {
  name           = var.name
  s3_bucket_name = var.delivery_bucket_name
  s3_key_prefix  = var.delivery_prefix

  snapshot_delivery_properties {
    delivery_frequency = var.delivery_frequency
  }

  depends_on = [
    aws_config_configuration_recorder.this,
    aws_iam_role_policy.config_s3,
  ]
}

resource "aws_config_configuration_recorder_status" "this" {
  name       = aws_config_configuration_recorder.this.name
  is_enabled = var.is_enabled

  depends_on = [aws_config_delivery_channel.this]
}

resource "aws_config_config_rule" "managed" {
  for_each = var.managed_rules

  name             = each.key
  description      = each.value.description
  input_parameters = each.value.input_parameters

  source {
    owner             = "AWS"
    source_identifier = each.value.source_identifier
  }

  dynamic "scope" {
    for_each = length(each.value.resource_types) > 0 ? [each.value.resource_types] : []
    content {
      compliance_resource_types = scope.value
    }
  }

  tags = var.tags

  depends_on = [aws_config_configuration_recorder_status.this]
}
