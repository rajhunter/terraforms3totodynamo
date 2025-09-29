variable "project_name" {
  description = "Project name (prefix for resources)"
  type        = string
}

variable "region" {
  description = "AWS region, e.g., us-east-1"
  type        = string
}

variable "seed_csv_path" {
  description = "Absolute path to the local CSV to upload"
  type        = string
}

