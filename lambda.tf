# Automatically zips lambda/polly_converter.py during "terraform apply".
data "archive_file" "polly_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/polly_converter.py"
  output_path = "${path.module}/.terraform/polly_converter.zip"
}

# Creates the Python 3.13 Lambda function with a 30-second timeout (plenty of time for multi-chunk audio).
resource "aws_lambda_function" "polly_converter" {
  function_name    = "${var.project_name}-function"
  role             = aws_iam_role.lambda_role.arn
  handler          = "polly_converter.lambda_handler"
  runtime          = "python3.13"
  timeout          = 30
  filename         = data.archive_file.polly_zip.output_path
  source_code_hash = data.archive_file.polly_zip.output_base64sha256

  environment {
    variables = {
      DESTINATION_BUCKET = aws_s3_bucket.destination.id
      VOICE_ID           = var.polly_voice_id
    }
  }
}

# Resource-based policy: Permits the Source S3 bucket to invoke this Lambda function.
resource "aws_lambda_permission" "allow_s3" {
  statement_id  = "AllowExecutionFromS3SourceBucket"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.polly_converter.function_name
  principal     = join(".", ["s3", "amazonaws", "com"])
  source_arn    = aws_s3_bucket.source.arn
}

# S3 Event Notification: Fires Lambda automatically whenever a ".txt" file is uploaded to Source bucket.
resource "aws_s3_bucket_notification" "txt_uploaded" {
  bucket     = aws_s3_bucket.source.id
  depends_on = [aws_lambda_permission.allow_s3]

  lambda_function {
    lambda_function_arn = aws_lambda_function.polly_converter.arn
    events              = ["s3:ObjectCreated:*"]
    filter_suffix       = ".txt"
  }
}
