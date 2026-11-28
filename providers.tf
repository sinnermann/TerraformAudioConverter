# Configures Terraform CLI version and downloads the AWS and Archive providers.
terraform {
  required_version = ">= 1.9.0"

  required_providers {
    # AWS provider: manages S3 buckets, IAM roles, and Lambda functions.
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.70"
    }
    # Archive provider: automatically packages lambda/polly_converter.py into a .zip file.
    archive = {
      source  = "hashicorp/archive"
      version = "~> 2.6"
    }
  }
}

# Sets the AWS Region and applies consistent tags to every resource created.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = "Lab"
      ManagedBy   = "Terraform"
    }
  }
}
