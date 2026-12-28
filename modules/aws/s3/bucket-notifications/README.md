# aws/s3/bucket-notifications

Configures `aws_s3_bucket_notification` rules on an existing S3 bucket and automatically provisions
the deduplicated `aws_lambda_permission` resources S3 needs to invoke target Lambda functions.

## Usage

```hcl
module "intake_notifications" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/s3/bucket-notifications?ref=aws-s3-bucket-notifications-v0.1.0"

  bucket_id  = module.data_lake.bucket
  bucket_arn = module.data_lake.arn

  lambda_notifications = {
    forms = {
      function_name = module.intake.function_name
      function_arn  = module.intake.function_arn
      filter_prefix = "intake/forms/"
    }
    audio = {
      function_name = module.intake.function_name
      function_arn  = module.intake.function_arn
      filter_prefix = "intake/audio/"
    }
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_lambda_permission.allow_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lambda_permission) | resource |
| [aws_s3_bucket_notification.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_notification) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_bucket_arn"></a> [bucket\_arn](#input\_bucket\_arn) | ARN of the S3 bucket (used as source\_arn on generated aws\_lambda\_permission resources). | `string` | n/a | yes |
| <a name="input_bucket_id"></a> [bucket\_id](#input\_bucket\_id) | Name (ID) of the S3 bucket to attach event notifications to. | `string` | n/a | yes |
| <a name="input_enable_eventbridge"></a> [enable\_eventbridge](#input\_enable\_eventbridge) | Deliver bucket events to Amazon EventBridge in addition to any configured Lambda targets. | `bool` | `false` | no |
| <a name="input_lambda_notifications"></a> [lambda\_notifications](#input\_lambda\_notifications) | Map of S3-to-Lambda notification rules keyed by a stable rule ID. The module creates one aws\_lambda\_permission per unique target function automatically. | <pre>map(object({<br/>    function_name = string<br/>    function_arn  = string<br/>    events        = optional(list(string), ["s3:ObjectCreated:*"])<br/>    filter_prefix = optional(string, null)<br/>    filter_suffix = optional(string, null)<br/>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | Name of the S3 bucket configured with notifications. |
| <a name="output_id"></a> [id](#output\_id) | ID of the S3 bucket notification configuration (equal to the bucket name). |
<!-- END_TF_DOCS -->
