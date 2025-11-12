import json
import os
import boto3
import time

s3 = boto3.client('s3')
RAW_BUCKET = os.environ['RAW_BUCKET']
URL_EXPIRY_S = int(os.environ.get('URL_EXPIRY_S', '900'))

def lambda_handler(event, context):
    body_str = event.get('body') or '{}'
    try:
        body = json.loads(body_str)
    except Exception:
        body = {}
    filename = body.get('filename')
    content_type = body.get('contentType', 'application/octet-stream')
    if not filename:
        return {"statusCode": 400, "body": json.dumps({"error": "filename is required"})}

    key = f"raw/{int(time.time())}-{filename}"
    url = s3.generate_presigned_url(
        ClientMethod='put_object',
        Params={'Bucket': RAW_BUCKET, 'Key': key, 'ContentType': content_type},
        ExpiresIn=URL_EXPIRY_S,
        HttpMethod='PUT'
    )
    return {
        "statusCode": 200,
        "headers": {"Content-Type": "application/json"},
        "body": json.dumps({"url": url, "key": key})
    }