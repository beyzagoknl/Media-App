
data "archive_file" "uploader_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../lambdas/uploader"
  output_path = "${path.module}/../build/uploader.zip"
}

data "archive_file" "processor_zip" {
  type        = "zip"
  source_dir  = "${path.module}/../lambdas/processor"
  output_path = "${path.module}/../build/processor.zip"
}

resource "aws_lambda_function" "uploader" {
  function_name    = "${var.project_name}-uploader"
  role             = aws_iam_role.uploader.arn
  handler          = "app.lambda_handler"  
  runtime          = "python3.11"
  filename         = data.archive_file.uploader_zip.output_path
  source_code_hash = data.archive_file.uploader_zip.output_base64sha256
  timeout          = 10

  environment {
    variables = {
      RAW_BUCKET   = aws_s3_bucket.raw.id
      URL_EXPIRY_S = tostring(var.presigned_url_expiry_seconds)
    }
  }
}

resource "aws_lambda_function" "processor" {
  function_name    = "${var.project_name}-processor"
  role             = aws_iam_role.processor.arn
  handler          = "app.lambda_handler"
  runtime          = "python3.11"
  filename         = data.archive_file.processor_zip.output_path
  source_code_hash = data.archive_file.processor_zip.output_base64sha256
  timeout          = 120

  environment {
    variables = {
      RAW_BUCKET       = aws_s3_bucket.raw.id
      PROCESSED_BUCKET = aws_s3_bucket.processed.id
    }
  }
}

##############################################
# API Gateway - HTTP API
##############################################

# API tanımı
resource "aws_apigatewayv2_api" "http_api" {
  name          = "${var.project_name}-http-api"
  protocol_type = "HTTP"
}

# Lambda ile entegrasyon
resource "aws_apigatewayv2_integration" "uploader_integration" {
  api_id                 = aws_apigatewayv2_api.http_api.id
  integration_type       = "AWS_PROXY"
  integration_uri        = aws_lambda_function.uploader.invoke_arn
  payload_format_version = "2.0"
}

# POST /upload rotası
resource "aws_apigatewayv2_route" "uploader_route" {
  api_id    = aws_apigatewayv2_api.http_api.id
  route_key = "POST /upload"
  target    = "integrations/${aws_apigatewayv2_integration.uploader_integration.id}"
}

# Stage (otomatik deploy)
resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.http_api.id
  name        = "$default"
  auto_deploy = true
}

##############################################
# Lambda Permissions
##############################################

# API Gateway -> Lambda Uploader
resource "aws_lambda_permission" "apigw_invoke" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.uploader.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_apigatewayv2_api.http_api.execution_arn}/*/*"
}

# S3 -> Lambda Processor
resource "aws_lambda_permission" "s3_invoke_processor" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.processor.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.raw.arn
}

##############################################
# S3 -> Lambda tetikleme bildirimi
##############################################

resource "aws_s3_bucket_notification" "raw_notifications" {
  bucket = aws_s3_bucket.raw.id

  lambda_function {
    lambda_function_arn = aws_lambda_function.processor.arn
    events              = ["s3:ObjectCreated:*"]
  }

  depends_on = [aws_lambda_permission.s3_invoke_processor]
}