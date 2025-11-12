# AWS Media Upload → Process → Store (Serverless Terraform)

**AWS eşleniği**: AKS → **Lambda/APIGW**, ACR → **ECR (opsiyonel)**, Storage → **S3 (raw/processed)**, Event Grid → **S3 Event**.

## Flow

User → API Gateway (POST /upload) → Uploader Lambda generates a presigned PUT URL → Client uploads the file to S3 under raw/ →
S3 ObjectCreated event → triggers the Processor Lambda → Processor Lambda copies/processes the file from raw/ to processed/.

## Deploy
```bash
aws configure

# Terraform
cd infra
terraform init
terraform apply -auto-approve
```

Output:
```bash
terraform output -raw api_endpoint
terraform output -raw raw_bucket
terraform output -raw processed_bucket
```

## Test 
```bash
ENDPOINT=$(terraform output -raw api_endpoint)
curl -s -X POST "$ENDPOINT/upload"   -H "Content-Type: application/json"   -d '{"filename":"example.jpg","contentType":"image/jpeg"}' | tee resp.json

URL=$(jq -r .url resp.json)
KEY=$(jq -r .key resp.json)

# Presigned URL i
curl -X PUT -H "Content-Type: image/jpeg" --upload-file ./example.jpg "$URL"


aws s3 ls s3://$(terraform output -raw processed_bucket)/processed/
```

## Clean
```bash
cd infra
terraform destroy
```

