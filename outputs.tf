# Prints the exact generated Source and Destination bucket names after "terraform apply".
output "source_bucket_name" {
  description = "S3 bucket where .txt files are uploaded"
  value       = aws_s3_bucket.source.id
}

output "destination_bucket_name" {
  description = "S3 bucket where generated .mp3 audio files are saved"
  value       = aws_s3_bucket.destination.id
}
