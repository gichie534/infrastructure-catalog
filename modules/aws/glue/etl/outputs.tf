output "database_name" {
  description = "Name of the created Glue Data Catalog database."
  value       = aws_glue_catalog_database.this.name
}

output "database_arn" {
  description = "ARN of the created Glue Data Catalog database."
  value       = aws_glue_catalog_database.this.arn
}

output "table_names" {
  description = "Names of the Glue Data Catalog tables created in this database."
  value       = sort(keys(aws_glue_catalog_table.this))
}

output "job_name" {
  description = "Name of the Glue ETL job, or null when no job was configured."
  value       = local.create_job ? aws_glue_job.this[0].name : null
}

output "job_arn" {
  description = "ARN of the Glue ETL job, or null when no job was configured."
  value       = local.create_job ? aws_glue_job.this[0].arn : null
}

output "role_arn" {
  description = "ARN of the Glue job IAM execution role, or null when no job was configured."
  value       = local.create_job ? aws_iam_role.glue[0].arn : null
}
