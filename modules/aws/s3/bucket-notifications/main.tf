# Wires S3 bucket object notifications to one or more Lambda functions (and optionally EventBridge)
# and grants S3 the resource-based invoke permissions required before the notification is registered.
#
# Note: AWS allows only one aws_s3_bucket_notification resource per bucket, so collect every rule
# for a given bucket into a single call to this module.

locals {
  # Deduplicate invoke permissions by function_name so multiple prefix rules targeting the same
  # Lambda create a single aws_lambda_permission.
  unique_functions = {
    for fn_name in distinct([for r in values(var.lambda_notifications) : r.function_name]) :
    fn_name => fn_name
  }
}

resource "aws_lambda_permission" "allow_s3" {
  for_each = local.unique_functions

  statement_id  = "AllowS3Invoke-${replace(each.key, "/[^a-zA-Z0-9-_]/", "-")}"
  action        = "lambda:InvokeFunction"
  function_name = each.value
  principal     = "s3.amazonaws.com"
  source_arn    = var.bucket_arn
}

resource "aws_s3_bucket_notification" "this" {
  bucket      = var.bucket_id
  eventbridge = var.enable_eventbridge

  dynamic "lambda_function" {
    for_each = var.lambda_notifications
    content {
      id                  = lambda_function.key
      lambda_function_arn = lambda_function.value.function_arn
      events              = lambda_function.value.events
      filter_prefix       = lambda_function.value.filter_prefix
      filter_suffix       = lambda_function.value.filter_suffix
    }
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
