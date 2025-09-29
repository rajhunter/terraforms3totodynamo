terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

data "aws_caller_identity" "current" {}

locals {
  csv_bucket_name = "${var.project_name}-csv-${data.aws_caller_identity.current.account_id}"
}

###############################################
# S3 bucket for CSV data
###############################################
resource "aws_s3_bucket" "csv_data" {
  bucket        = local.csv_bucket_name
  force_destroy = true
  tags          = { Project = var.project_name }
}

resource "aws_s3_bucket_public_access_block" "csv_data" {
  bucket                  = aws_s3_bucket.csv_data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "csv_data" {
  bucket = aws_s3_bucket.csv_data.id
  versioning_configuration { status = "Enabled" }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "csv_data" {
  bucket = aws_s3_bucket.csv_data.id
  rule {
    apply_server_side_encryption_by_default { sse_algorithm = "AES256" }
  }
}

# Upload your local CSV into s3://<bucket>/incoming/seed.csv
resource "aws_s3_object" "seed_csv" {
  bucket = aws_s3_bucket.csv_data.id
  key    = "incoming/seed.csv"
  source = var.seed_csv_path
  etag   = filemd5(var.seed_csv_path)

  depends_on = [aws_s3_bucket_public_access_block.csv_data]
}

###############################################
# DynamoDB: population_stats
###############################################
resource "aws_dynamodb_table" "population_stats" {
  name         = "population_stats"
  billing_mode = "PAY_PER_REQUEST"

  # Keys: HASH = Area (N), RANGE = K (S)
  hash_key  = "Area"
  range_key = "K"

  attribute {
    name = "Area"
    type = "N"
  }

  attribute {
    name = "K"
    type = "S"
  }

  # Optional GSI to query by Year across Areas
  attribute {
    name = "Year"
    type = "N"
  }

  global_secondary_index {
    name            = "byYear"
    hash_key        = "Year"
    range_key       = "Area"
    projection_type = "ALL"
    # No read/write capacities needed with PAY_PER_REQUEST
  }

  server_side_encryption {
    enabled = true
  }

  # (Optional) nice to have
  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Project = var.project_name
  }
}


###############################################
# Outputs
###############################################
output "csv_bucket_name" {
  value = aws_s3_bucket.csv_data.bucket
}

output "csv_file_key" {
  value = aws_s3_object.seed_csv.key
}

output "dynamodb_table_name" {
  value = aws_dynamodb_table.population_stats.name
}
