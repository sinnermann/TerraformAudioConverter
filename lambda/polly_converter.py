import json
import logging
import os
import urllib.parse
import boto3

# Configure CloudWatch logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

# Initialize AWS S3 and Amazon Polly clients
s3 = boto3.client("s3")
polly = boto3.client("polly")

# Read destination bucket name and preferred Polly voice from Lambda Environment Variables
DESTINATION_BUCKET = os.environ["DESTINATION_BUCKET"]
VOICE_ID = os.environ.get("VOICE_ID", "Emma")

def split_text_chunks(text, max_chars=2800):
    """Splits long text cleanly at sentence/word boundaries to stay under Polly's 3,000-char limit."""
    chunks = []
    remaining = text.strip()
    while len(remaining) > max_chars:
        split_idx = remaining.rfind(". ", 0, max_chars)
        if split_idx == -1:
            split_idx = remaining.rfind(" ", 0, max_chars)
        if split_idx == -1:
            split_idx = max_chars
        else:
            split_idx += 1
        chunks.append(remaining[:split_idx].strip())
        remaining = remaining[split_idx:].strip()
    if remaining:
        chunks.append(remaining)
    return chunks

def lambda_handler(event, context):
    for record in event["Records"]:
        source_bucket = record["s3"]["bucket"]["name"]
        text_file_key = urllib.parse.unquote_plus(record["s3"]["object"]["key"])
        audio_key = os.path.splitext(text_file_key)[0] + ".mp3"

        logger.info(f"Reading s3://{source_bucket}/{text_file_key}")
        obj = s3.get_object(Bucket=source_bucket, Key=text_file_key)
        text = obj["Body"].read().decode("utf-8")

        if not text.strip():
            logger.warning("Uploaded text file is empty; skipping.")
            continue

        # Split long documents into <= 2,800-character chunks so Polly never fails on long articles
        chunks = split_text_chunks(text)
        logger.info(f"Converting {len(chunks)} text chunk(s) using Polly voice '{VOICE_ID}'...")

        combined_audio = bytearray()
        for idx, chunk in enumerate(chunks, start=1):
            response = polly.synthesize_speech(
                Text=chunk,
                OutputFormat="mp3",
                VoiceId=VOICE_ID
            )
            combined_audio.extend(response["AudioStream"].read())
            logger.info(f"Synthesized chunk {idx}/{len(chunks)}")

        # Upload the final MP3 audio file to the Destination S3 bucket
        s3.put_object(
            Bucket=DESTINATION_BUCKET,
            Key=audio_key,
            Body=bytes(combined_audio),
            ContentType="audio/mpeg"
        )
        logger.info(f"Saved audio file -> s3://{DESTINATION_BUCKET}/{audio_key}")

    return {
        "statusCode": 200,
        "body": json.dumps("Text-to-Speech conversion completed successfully!")
    }
