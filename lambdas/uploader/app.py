import boto3
import os
import json
import time

AWS_REGION = os.environ.get("AWS_REGION", "eu-central-1")

s3 = boto3.client("s3", region_name=AWS_REGION, endpoint_url=f"https://s3.{AWS_REGION}.amazonaws.com")

def lambda_handler(event, context):
    body = json.loads(event["body"])
    filename = body["filename"]
    content_type = body["contentType"]

    raw_bucket = os.environ["RAW_BUCKET"]
    key = f"raw/{int(time.time())}-{filename}"

    presigned_url = s3.generate_presigned_url(
        "put_object",
        Params={
            "Bucket": raw_bucket,
            "Key": key,
            "ContentType": content_type,
        },
        ExpiresIn=int(os.environ.get("URL_EXPIRY_S", "900"))
    )

    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({
            "url": presigned_url,
            "key": key
        })
    }