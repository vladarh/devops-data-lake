output "s3_buckets" {
  value = {
    raw       = module.s3_raw.bucket_id
    processed = module.s3_processed.bucket_id
    curated   = module.s3_curated.bucket_id
    athena    = module.s3_athena.bucket_id
  }
}

output "glue_database" {
  value = aws_glue_catalog_database.main.name
}

output "athena_workgroup" {
  value = aws_athena_workgroup.main.name
}

output "monitoring_dashboard" {
  value = module.monitoring.dashboard_url
}

output "sns_topic" {
  value = module.monitoring.sns_topic_arn
}

output "quick_start" {
  value = <<-EOT

  =====================================================
              DATA LAKE DEPLOYED!
  =====================================================

  1. Upload test data:
     aws s3 cp test.csv s3://${module.s3_raw.bucket_id}/sales/

  2. Query with Athena in AWS Console:
     - Go to Athena
     - Select workgroup: ${aws_athena_workgroup.main.name}
     - Select database: ${aws_glue_catalog_database.main.name}

  3. Check dashboard:
     ${module.monitoring.dashboard_url}

  =====================================================

  EOT
}
