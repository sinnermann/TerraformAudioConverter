# AWS Region where all resources will be provisioned (defaults to us-east-1).
variable "aws_region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1"
}

# Prefix applied to IAM and Lambda resource names.
variable "project_name" {
  description = "Prefix used for naming AWS resources"
  type        = string
  default     = "polly-audio-converter"
}

# Globally unique prefix for the Source and Destination S3 buckets (set in terraform.tfvars).
variable "bucket_prefix" {
  description = "Globally unique prefix for source and destination S3 buckets"
  type        = string
}

# Amazon Polly voice used for speech synthesis (defaults to British English female voice Emma).
variable "polly_voice_id" {
  description = "Amazon Polly VoiceId (e.g., Emma, Amy, Matthew, Joanna)"
  type        = string
  default     = "Emma"
}
