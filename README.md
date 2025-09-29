# terraforms3totodynamo
# lambda
# terraform

# 🌍 Terraform Project

This repository contains Terraform configurations for provisioning infrastructure.

---

## 📦 Prerequisites

- **Terraform** (v1.x or later)
- **AWS CLI** installed and configured with valid credentials
- A GitHub account + SSH setup (if cloning/pushing code)

---

## 🚀 Install Terraform on macOS

### Option 1: Install via Homebrew (Recommended)
```bash
brew update
brew install terraform
terraform -version

### Option terraform init 

# Initialize Terraform working directory
terraform init

# Validate configuration
terraform validate

# Validate dynamodb

aws dynamodb describe-table --table-name population_stats --region us-east-1

# Validate query

aws dynamodb scan \
  --table-name population_stats \
  --region us-east-1 \
  --limit 
