# AWS Glue Data Catalog database, declarative external tables (for Athena/Lakehouse SQL), and an
# optional Glue ETL job (Python Shell or Spark) with a least-privilege IAM execution role.

locals {
  create_job = var.job != null
  is_spark   = local.create_job && var.job.command_name != "pythonshell"
}

resource "aws_glue_catalog_database" "this" {
  name        = var.database_name
  description = var.database_description
  tags        = var.tags
}

resource "aws_glue_catalog_table" "this" {
  for_each = var.tables

  name          = each.key
  database_name = aws_glue_catalog_database.this.name
  description   = each.value.description
  table_type    = each.value.table_type
  parameters    = each.value.parameters

  storage_descriptor {
    location      = each.value.location
    input_format  = each.value.input_format
    output_format = each.value.output_format

    ser_de_info {
      serialization_library = each.value.serialization_library
      parameters            = each.value.serde_parameters
    }

    dynamic "columns" {
      for_each = each.value.columns
      content {
        name    = columns.value.name
        type    = columns.value.type
        comment = columns.value.comment
      }
    }
  }
}

data "aws_iam_policy_document" "glue_assume" {
  count = local.create_job ? 1 : 0

  statement {
    sid     = "AllowGlueAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "glue" {
  count = local.create_job ? 1 : 0

  name               = "${var.job.name}-glue-exec"
  assume_role_policy = data.aws_iam_policy_document.glue_assume[0].json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  count = local.create_job ? 1 : 0

  role       = aws_iam_role.glue[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

data "aws_iam_policy_document" "glue_s3" {
  count = local.create_job && length(var.s3_bucket_arns) > 0 ? 1 : 0

  statement {
    sid       = "AllowBucketListing"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = var.s3_bucket_arns
  }

  statement {
    sid = "AllowObjectReadWrite"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
    ]
    resources = [for arn in var.s3_bucket_arns : "${arn}/*"]
  }
}

resource "aws_iam_role_policy" "glue_s3" {
  count = local.create_job && length(var.s3_bucket_arns) > 0 ? 1 : 0

  name   = "s3-data-access"
  role   = aws_iam_role.glue[0].id
  policy = data.aws_iam_policy_document.glue_s3[0].json
}

resource "aws_iam_role_policy" "additional" {
  for_each = local.create_job ? var.additional_inline_policies : {}

  name   = each.key
  role   = aws_iam_role.glue[0].id
  policy = each.value
}

resource "aws_glue_security_configuration" "this" {
  count = local.create_job ? 1 : 0

  name = "${var.job.name}-sec"

  encryption_configuration {
    cloudwatch_encryption {
      cloudwatch_encryption_mode = "DISABLED"
    }
    job_bookmarks_encryption {
      job_bookmarks_encryption_mode = "DISABLED"
    }
    s3_encryption {
      s3_encryption_mode = "SSE-S3"
    }
  }
}

resource "aws_glue_job" "this" {
  count = local.create_job ? 1 : 0

  name                   = var.job.name
  description            = var.job.description
  role_arn               = aws_iam_role.glue[0].arn
  glue_version           = var.job.glue_version
  max_capacity           = local.is_spark ? null : var.job.max_capacity
  worker_type            = local.is_spark ? var.job.worker_type : null
  number_of_workers      = local.is_spark ? var.job.number_of_workers : null
  timeout                = var.job.timeout
  max_retries            = var.job.max_retries
  security_configuration = aws_glue_security_configuration.this[0].name
  default_arguments      = var.job.default_arguments

  command {
    name            = var.job.command_name
    script_location = var.job.script_location
    python_version  = var.job.python_version
  }

  tags = var.tags

  depends_on = [aws_iam_role_policy_attachment.glue_service]
}
