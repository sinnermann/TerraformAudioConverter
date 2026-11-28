# 🔊 Serverless Text-to-Speech Audio Converter on AWS (Terraform + S3 + Lambda + Polly)

An automated, event-driven text-to-speech pipeline provisioned entirely with **Terraform**. Uploading a `.txt` file (blog post, article, or book excerpt) to the Source S3 bucket automatically triggers a Python 3.13 AWS Lambda function that splits long text into safe chunks, synthesizes natural-sounding speech via **Amazon Polly**, and saves the resulting `.mp3` audio file to the Destination S3 bucket.

---

## 🏗️ How It Works

1. **Infrastructure Provisioning (`terraform apply`):**
   - **2 Private S3 Buckets (`s3.tf`):** Source bucket (`<prefix>-source`) for input `.txt` files and Destination bucket (`<prefix>-destination`) for generated `.mp3` audio files, both configured with `force_destroy = true`.
   - **Least-Privilege IAM Role (`iam.tf`):** Grants Lambda read-only access to the Source bucket (`s3:GetObject`), write-only access to the Destination bucket (`s3:PutObject`), permission to call `polly:SynthesizeSpeech`, and CloudWatch logging permissions.
   - **Serverless Compute & Event Trigger (`lambda.tf`):** Automatically zips `lambda/polly_converter.py`, deploys a Python 3.13 Lambda function (30-second timeout), and attaches an S3 `ObjectCreated` event trigger filtered to `.txt` files.
2. **Automated Testing (`python test_polly.py`):**
   - Uploads `sample_article.txt` to the Source bucket, waits for Lambda + Amazon Polly to generate `sample_article.mp3`, and downloads the audio file locally for immediate playback.

---

## 🛠️ Engineering Improvements & Troubleshooting Lessons Learned

1. **Automatic Text Chunking (`split_text_chunks`) for Polly's 3,000-Character Limit:**
   - **Issue:** Amazon Polly's synchronous `SynthesizeSpeech` API enforces a 3,000 billed-character limit per request, causing large `.txt` files to fail unless manually split beforehand.
   - **Fix:** Implemented `split_text_chunks()` in `lambda/polly_converter.py` to split incoming documents cleanly at sentence/word boundaries (`<= 2,800` characters per chunk), synthesize each chunk sequentially, and combine the resulting MP3 audio stream into a single seamless `.mp3` file.
2. **Dynamic Bucket & Voice Configuration via Environment Variables:**
   - **Issue:** Hardcoding S3 bucket names inside Lambda code makes deployments brittle across environments.
   - **Fix:** Passed `DESTINATION_BUCKET` and `VOICE_ID` (defaulting to `Emma`) via Terraform's `environment` block in `lambda.tf`.
3. **Verifying Terraform State Before Running End-to-End Test Scripts:**
   - **Issue:** Running `python test_polly.py` before running `terraform apply` raised `ParamValidationError: Invalid bucket name ""` because `terraform output` had no state file to read from.
   - **Fix:** Executed `terraform apply -auto-approve` first so Terraform provisioned the buckets and populated `terraform.tfstate` before running `test_polly.py`.

---

## 📂 Repository Structure

```text
├── lambda/
│   └── polly_converter.py        # Python 3.13 Lambda handler with automatic text chunking
├── providers.tf                  # Terraform & AWS/Archive provider setup + default tags
├── variables.tf                  # Input variables (aws_region, project_name, bucket_prefix, polly_voice_id)
├── s3.tf                         # Source & Destination private S3 buckets
├── iam.tf                        # Least-privilege IAM execution role and inline policies
├── lambda.tf                     # Automated ZIP packaging, Lambda function & .txt S3 trigger
├── outputs.tf                    # Outputs generated Source and Destination bucket names
├── test_polly.py                 # Automated end-to-end test & MP3 download script
├── terraform.tfvars.example      # Example variable configuration
└── README.md                     # Architecture overview, troubleshooting & quick start
```

---

## 🚀 Quick Start & Cleanup

1. **Configure your variables:**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars and set bucket_prefix = "your-unique-polly-prefix"
   ```
2. **Deploy the infrastructure:**
   ```bash
   terraform init
   terraform apply -auto-approve
   ```
3. **Run the automated end-to-end test and download `sample_article.mp3`:**
   ```bash
   pip install boto3
   python test_polly.py
   ```
4. **Destroy all AWS resources (Clean Up):**
   ```bash
   terraform destroy -auto-approve
   ```
