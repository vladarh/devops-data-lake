terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Project     = "data-lake"
      Environment = var.environment
      ManagedBy   = "terraform"
      Owner       = "devops-team"
    }
  }
}

resource "random_id" "suffix" {
  byte_length = 4
}

locals {
  name_prefix = "dl-${var.environment}-${random_id.suffix.hex}"
}

# ============================================
# S3 DATA LAKE BUCKETS
# ============================================

module "s3_raw" {
  source      = "../../modules/s3"
  bucket_name = "${local.name_prefix}-raw"
  environment = var.environment
}

module "s3_processed" {
  source      = "../../modules/s3"
  bucket_name = "${local.name_prefix}-processed"
  environment = var.environment
}

module "s3_curated" {
  source            = "../../modules/s3"
  bucket_name       = "${local.name_prefix}-curated"
  environment       = var.environment
  enable_versioning = false
}

module "s3_athena" {
  source                 = "../../modules/s3"
  bucket_name            = "${local.name_prefix}-athena-results"
  environment            = var.environment
  enable_versioning      = false
  lifecycle_glacier_days = 30
}

# ============================================
# GLUE CATALOG
# ============================================

resource "aws_glue_catalog_database" "main" {
  name        = replace("${local.name_prefix}_db", "-", "_")
  description = "Data Lake catalog database - ${var.environment}"
}

# IAM Role for Glue
resource "aws_iam_role" "glue" {
  name = "${local.name_prefix}-glue-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "glue.amazonaws.com"
      }
    }]
  })
}

resource "aws_iam_role_policy" "glue_s3" {
  name = "${local.name_prefix}-glue-s3-policy"
  role = aws_iam_role.glue.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          module.s3_raw.bucket_arn,
          "${module.s3_raw.bucket_arn}/*",
          module.s3_processed.bucket_arn,
          "${module.s3_processed.bucket_arn}/*",
          module.s3_curated.bucket_arn,
          "${module.s3_curated.bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSGlueServiceRole"
}

# ============================================
# ATHENA
# ============================================

resource "aws_athena_workgroup" "main" {
  name = "${local.name_prefix}-workgroup"

  configuration {
    result_configuration {
      output_location = "s3://${module.s3_athena.bucket_id}/results/"
    }

    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    bytes_scanned_cutoff_per_query     = 10737418240
  }

  tags = {
    Environment = var.environment
  }
}

# ============================================
# MONITORING
# ============================================

module "monitoring" {
  source = "../../modules/monitoring"

  environment        = var.environment
  alert_email        = var.alert_email
  monthly_budget_usd = var.monthly_budget

  s3_buckets = [
    module.s3_raw.bucket_id,
    module.s3_processed.bucket_id,
    module.s3_curated.bucket_id
  ]
}
