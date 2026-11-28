import subprocess
import time
import boto3

source_bucket = subprocess.check_output(["terraform", "output", "-raw", "source_bucket_name"], text=True).strip()
dest_bucket = subprocess.check_output(["terraform", "output", "-raw", "destination_bucket_name"], text=True).strip()

s3 = boto3.client("s3", region_name="us-east-1")

sample_text = (
    "Welcome to your automated AWS Polly Audio Converter built with Terraform! "
    "Whenever a text file is uploaded to Amazon S3, AWS Lambda automatically converts it "
    "into natural-sounding speech and saves the MP3 audio file in your destination bucket."
)
with open("sample_article.txt", "w", encoding="utf-8") as f:
    f.write(sample_text)

print(f"Uploading sample_article.txt to s3://{source_bucket}/sample_article.txt...")
s3.upload_file("sample_article.txt", source_bucket, "sample_article.txt")

print("Waiting 5 seconds for Lambda + Amazon Polly to generate sample_article.mp3...")
time.sleep(5)

s3.download_file(dest_bucket, "sample_article.mp3", "sample_article.mp3")
print("SUCCESS! Downloaded sample_article.mp3 to your folder—double-click it to listen!")
