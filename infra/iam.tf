data "aws_iam_policy_document" "uploader_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "uploader" {
  name               = "${var.project_name}-uploader-role"
  assume_role_policy = data.aws_iam_policy_document.uploader_assume.json
}

data "aws_iam_policy_document" "uploader_policy" {
  statement {
    actions = ["s3:PutObject", "s3:DeleteObject", "s3:PutObjectAcl"]
    resources = [
      "${aws_s3_bucket.raw.arn}/*"
    ]
  }
  statement {
    actions = ["s3:GetBucketLocation"]
    resources = [aws_s3_bucket.raw.arn]
  }
  statement {
    actions   = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"]
    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_policy" "uploader" {
  name   = "${var.project_name}-uploader-policy"
  policy = data.aws_iam_policy_document.uploader_policy.json
}

resource "aws_iam_role_policy_attachment" "uploader_attach" {
  role       = aws_iam_role.uploader.name
  policy_arn = aws_iam_policy.uploader.arn
}

# Processor role
data "aws_iam_policy_document" "processor_assume" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "processor" {
  name               = "${var.project_name}-processor-role"
  assume_role_policy = data.aws_iam_policy_document.processor_assume.json
}

data "aws_iam_policy_document" "processor_policy" {
  statement {
    actions = ["s3:GetObject", "s3:PutObject", "s3:CopyObject"]
    resources = [
      "${aws_s3_bucket.raw.arn}/*",
      "${aws_s3_bucket.processed.arn}/*"
    ]
  }
  statement {
    actions = ["s3:ListBucket"]
    resources = [
      aws_s3_bucket.raw.arn,
      aws_s3_bucket.processed.arn
    ]
  }
  statement {
    actions   = ["logs:CreateLogGroup","logs:CreateLogStream","logs:PutLogEvents"]
    resources = ["arn:aws:logs:*:*:*"]
  }
}

resource "aws_iam_policy" "processor" {
  name   = "${var.project_name}-processor-policy"
  policy = data.aws_iam_policy_document.processor_policy.json
}

resource "aws_iam_role_policy_attachment" "processor_attach" {
  role       = aws_iam_role.processor.name
  policy_arn = aws_iam_policy.processor.arn
}