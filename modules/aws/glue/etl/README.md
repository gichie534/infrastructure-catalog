# aws/glue/etl

Provisions an AWS Glue Data Catalog database, declarative external tables (queryable via Athena),
and an optional AWS Glue ETL job (`pythonshell` or Spark `glueetl`) with a least-privilege IAM role
and SSE-S3 security configuration.

## Usage

```hcl
module "analytics_glue" {
  source = "git::https://github.com/gichie534/infrastructure-catalog.git//modules/aws/glue/etl?ref=aws-glue-etl-v0.1.0"

  database_name  = "feedback_analytics"
  s3_bucket_arns = [module.data_lake.arn]

  tables = {
    processed_feedback = {
      location = "s3://${module.data_lake.bucket}/processed/"
      columns = [
        { name = "customer_id", type = "string" },
        { name = "sentiment", type = "string" },
      ]
    }
  }

  job = {
    name            = "feedback-clean-etl"
    script_location = "s3://${module.data_lake.bucket}/scripts/glue_clean_etl.py"
    command_name    = "pythonshell"
    max_capacity    = 0.0625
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
| [aws_glue_catalog_database.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/glue_catalog_database) | resource |
| [aws_glue_catalog_table.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/glue_catalog_table) | resource |
| [aws_glue_job.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/glue_job) | resource |
| [aws_glue_security_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/glue_security_configuration) | resource |
| [aws_iam_role.glue](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.additional](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.glue_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.glue_service](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_policy_document.glue_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.glue_s3](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_additional_inline_policies"></a> [additional\_inline\_policies](#input\_additional\_inline\_policies) | Optional extra least-privilege inline JSON policies attached to the Glue job role (e.g. SageMaker Feature Store PutRecord). | `map(string)` | `{}` | no |
| <a name="input_database_description"></a> [database\_description](#input\_database\_description) | Optional human-readable description for the Glue Data Catalog database. | `string` | `""` | no |
| <a name="input_database_name"></a> [database\_name](#input\_database\_name) | Name of the AWS Glue Data Catalog database (lowercase letters, digits, underscores). | `string` | n/a | yes |
| <a name="input_job"></a> [job](#input\_job) | Optional AWS Glue ETL job configuration (null skips creating a job and execution role).<br/>Supports both lightweight `pythonshell` jobs (set `max_capacity`, e.g. 0.0625 or 1.0) and<br/>Spark `glueetl` jobs (set `worker_type` and `number_of_workers`). | <pre>object({<br/>    name              = string<br/>    description       = optional(string, "")<br/>    script_location   = string<br/>    command_name      = optional(string, "pythonshell")<br/>    python_version    = optional(string, "3.9")<br/>    glue_version      = optional(string, "3.0")<br/>    max_capacity      = optional(number, 0.0625)<br/>    worker_type       = optional(string, null)<br/>    number_of_workers = optional(number, null)<br/>    timeout           = optional(number, 15)<br/>    max_retries       = optional(number, 0)<br/>    default_arguments = optional(map(string), {})<br/>  })</pre> | `null` | no |
| <a name="input_s3_bucket_arns"></a> [s3\_bucket\_arns](#input\_s3\_bucket\_arns) | ARNs of S3 buckets the Glue job execution role may read from and write to. | `list(string)` | `[]` | no |
| <a name="input_tables"></a> [tables](#input\_tables) | Declarative Glue Data Catalog external tables keyed by table name. | <pre>map(object({<br/>    description           = optional(string, "")<br/>    table_type            = optional(string, "EXTERNAL_TABLE")<br/>    location              = string<br/>    input_format          = optional(string, "org.apache.hadoop.mapred.TextInputFormat")<br/>    output_format         = optional(string, "org.apache.hadoop.hive.ql.io.HiveIgnoreKeyTextOutputFormat")<br/>    serialization_library = optional(string, "org.openx.data.jsonserde.JsonSerDe")<br/>    serde_parameters      = optional(map(string), {})<br/>    parameters            = optional(map(string), { "classification" = "json" })<br/>    columns = list(object({<br/>      name    = string<br/>      type    = string<br/>      comment = optional(string, "")<br/>    }))<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags applied to every taggable resource created by this module. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_database_arn"></a> [database\_arn](#output\_database\_arn) | ARN of the created Glue Data Catalog database. |
| <a name="output_database_name"></a> [database\_name](#output\_database\_name) | Name of the created Glue Data Catalog database. |
| <a name="output_job_arn"></a> [job\_arn](#output\_job\_arn) | ARN of the Glue ETL job, or null when no job was configured. |
| <a name="output_job_name"></a> [job\_name](#output\_job\_name) | Name of the Glue ETL job, or null when no job was configured. |
| <a name="output_role_arn"></a> [role\_arn](#output\_role\_arn) | ARN of the Glue job IAM execution role, or null when no job was configured. |
| <a name="output_table_names"></a> [table\_names](#output\_table\_names) | Names of the Glue Data Catalog tables created in this database. |
<!-- END_TF_DOCS -->
