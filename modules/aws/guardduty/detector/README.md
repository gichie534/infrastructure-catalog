# aws/guardduty/detector

Provisions a regional Amazon GuardDuty threat detector with configurable `S3_DATA_EVENTS`
protection. Because AWS allows only one GuardDuty detector per account and region, gate this
module behind an opt-in flag in labs targeting shared accounts.

## Usage

```hcl
module "guardduty" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/guardduty/detector?ref=aws-guardduty-detector-v0.1.0"

  enable                       = true
  finding_publishing_frequency = "SIX_HOURS"
  enable_s3_logs               = true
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
| [aws_guardduty_detector.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/guardduty_detector) | resource |
| [aws_guardduty_detector_feature.s3_data_events](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/guardduty_detector_feature) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_enable"></a> [enable](#input\_enable) | Enable the regional Amazon GuardDuty detector. | `bool` | `true` | no |
| <a name="input_enable_s3_logs"></a> [enable\_s3\_logs](#input\_enable\_s3\_logs) | Enable GuardDuty S3 data event monitoring (S3\_DATA\_EVENTS feature) to detect anomalous bucket access. | `bool` | `true` | no |
| <a name="input_finding_publishing_frequency"></a> [finding\_publishing\_frequency](#input\_finding\_publishing\_frequency) | Frequency of notifications sent for updated GuardDuty findings: FIFTEEN\_MINUTES, ONE\_HOUR, or SIX\_HOURS. | `string` | `"SIX_HOURS"` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to the GuardDuty detector. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_account_id"></a> [account\_id](#output\_account\_id) | AWS account ID owning the detector. |
| <a name="output_arn"></a> [arn](#output\_arn) | ARN of the regional GuardDuty detector. |
| <a name="output_detector_id"></a> [detector\_id](#output\_detector\_id) | ID of the regional GuardDuty detector. |
<!-- END_TF_DOCS -->
