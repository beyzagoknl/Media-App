import json
import os
import urllib.parse
import boto3

s3 = boto3.client('s3')
RAW_BUCKET = os.environ['RAW_BUCKET']
PROCESSED_BUCKET = os.environ['PROCESSED_BUCKET']
AWS_REGION = os.environ.get("AWS_REGION", "eu-central-1")
s3 = boto3.client("s3", region_name="eu-central-1")

def lambda_handler(event, context):
    # Multiple records possible
    for record in event.get('Records', []):
        src_bucket = record['s3']['bucket']['name']
        src_key = urllib.parse.unquote_plus(record['s3']['object']['key'])
        if not src_key.startswith('raw/'):
            continue
        dst_key = src_key.replace('raw/', 'processed/', 1)
        print(f"Copy s3://{src_bucket}/{src_key} -> s3://{PROCESSED_BUCKET}/{dst_key}")
        s3.copy_object(Bucket=PROCESSED_BUCKET, Key=dst_key,
                       CopySource={'Bucket': src_bucket, 'Key': src_key},
                       MetadataDirective='REPLACE',
                       Metadata={'processed': 'true'})
    return {"statusCode": 200, "body": json.dumps({"status": "ok"})}