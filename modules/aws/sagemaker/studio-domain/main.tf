# Amazon SageMaker Studio Domain (modern Studio web portal) plus IAM execution role and user
# profiles for visually browsing Feature Store, Model Registry, Pipelines, and Endpoints ($0 idle
# when no compute spaces are running).

data "aws_iam_policy_document" "sagemaker_assume" {
  statement {
    sid     = "AllowSageMakerAssumeRole"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["sagemaker.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "studio" {
  name               = "${var.name}-studio-exec"
  assume_role_policy = data.aws_iam_policy_document.sagemaker_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "sagemaker_full" {
  role       = aws_iam_role.studio.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSageMakerFullAccess"
}

resource "aws_iam_role_policy_attachment" "additional" {
  for_each = toset(var.additional_policy_arns)

  role       = aws_iam_role.studio.name
  policy_arn = each.value
}

data "aws_iam_policy_document" "studio_s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  statement {
    sid       = "AllowBucketListing"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = var.s3_bucket_arns
  }

  statement {
    sid       = "AllowObjectReadWrite"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = [for arn in var.s3_bucket_arns : "${arn}/*"]
  }
}

resource "aws_iam_role_policy" "studio_s3" {
  count = length(var.s3_bucket_arns) > 0 ? 1 : 0

  name   = "studio-s3-data"
  role   = aws_iam_role.studio.id
  policy = data.aws_iam_policy_document.studio_s3[0].json
}

resource "aws_sagemaker_domain" "this" {
  domain_name             = var.name
  auth_mode               = var.auth_mode
  vpc_id                  = var.vpc_id
  subnet_ids              = var.subnet_ids
  app_network_access_type = var.app_network_access_type

  default_user_settings {
    execution_role      = aws_iam_role.studio.arn
    studio_web_portal   = "ENABLED"
    default_landing_uri = "studio::"
  }

  retention_policy {
    home_efs_file_system = var.home_efs_retention_policy
  }

  tags = var.tags

  depends_on = [aws_iam_role_policy_attachment.sagemaker_full]
}

resource "aws_sagemaker_user_profile" "this" {
  for_each = toset(var.user_profiles)

  domain_id         = aws_sagemaker_domain.this.id
  user_profile_name = each.value

  user_settings {
    execution_role      = aws_iam_role.studio.arn
    studio_web_portal   = "ENABLED"
    default_landing_uri = "studio::"
  }

  tags = var.tags
}
