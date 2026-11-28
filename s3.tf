# 1. SOURCE BUCKET: Where .txt files (blogs, articles, book excerpts) are uploaded to trigger Lambda.
# force_destroy = true lets "terraform destroy" remove the bucket even if files remain inside.
resource "aws_s3_bucket" "source" {
  bucket        = "${var.bucket_prefix}-source"
  force_destroy = true
}

# Keeps the Source S3 bucket completely private.
resource "aws_s3_bucket_public_access_block" "source" {
  bucket                  = aws_s3_bucket.source.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# 2. DESTINATION BUCKET: Where Lambda saves the generated .mp3 spoken audio files.
resource "aws_s3_bucket" "destination" {
  bucket        = "${var.bucket_prefix}-destination"
  force_destroy = true
}

# Keeps the Destination S3 bucket completely private.
resource "aws_s3_bucket_public_access_block" "destination" {
  bucket                  = aws_s3_bucket.destination.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
