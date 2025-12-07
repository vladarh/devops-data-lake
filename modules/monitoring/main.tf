variable "environment" {
  type = string
}

variable "s3_buckets" {
  type = list(string)
}

variable "alert_email" {
  type = string
}

variable "monthly_budget_usd" {
  type    = number
  default = 50
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

# SNS Topic для алертов
resource "aws_sns_topic" "alerts" {
  name = "data-lake-alerts-${var.environment}"

  tags = {
    Environment = var.environment
  }
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "DataLake-${var.environment}"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "text"
        x      = 0
        y      = 0
        width  = 24
        height = 1
        properties = {
          markdown = "# Data Lake Monitoring - ${upper(var.environment)}"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 1
        width  = 12
        height = 6
        properties = {
          title   = "S3 Bucket Size (Bytes)"
          region  = data.aws_region.current.name
          view    = "timeSeries"
          stacked = false
          metrics = [
            for bucket in var.s3_buckets : [
              "AWS/S3", "BucketSizeBytes",
              "BucketName", bucket,
              "StorageType", "StandardStorage",
              { label = bucket }
            ]
          ]
          period = 86400
          stat   = "Average"
        }
      },
      {
        type   = "metric"
        x      = 12
        y      = 1
        width  = 12
        height = 6
        properties = {
          title   = "S3 Number of Objects"
          region  = data.aws_region.current.name
          view    = "timeSeries"
          stacked = false
          metrics = [
            for bucket in var.s3_buckets : [
              "AWS/S3", "NumberOfObjects",
              "BucketName", bucket,
              "StorageType", "AllStorageTypes",
              { label = bucket }
            ]
          ]
          period = 86400
          stat   = "Average"
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 7
        width  = 12
        height = 6
        properties = {
          title   = "S3 Requests (All Buckets)"
          region  = data.aws_region.current.name
          view    = "timeSeries"
          stacked = true
          metrics = [
            ["AWS/S3", "AllRequests", { stat = "Sum", label = "All Requests" }],
            ["AWS/S3", "GetRequests", { stat = "Sum", label = "GET" }],
            ["AWS/S3", "PutRequests", { stat = "Sum", label = "PUT" }]
          ]
          period = 300
        }
      }
    ]
  })
}

# Budget Alert
resource "aws_budgets_budget" "monthly" {
  name         = "data-lake-monthly-${var.environment}"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    notification_type         = "ACTUAL"
    subscriber_sns_topic_arns = [aws_sns_topic.alerts.arn]
  }

  notification {
    comparison_operator       = "GREATER_THAN"
    threshold                 = 100
    threshold_type            = "PERCENTAGE"
    notification_type         = "FORECASTED"
    subscriber_sns_topic_arns = [aws_sns_topic.alerts.arn]
  }
}
