terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"
}

resource "random_id" "suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "public_test" {
  bucket        = "wiz-iac-public-test-${random_id.suffix.hex}"
  force_destroy = true

  tags = {
    Name        = "WizIaCPublicTestBucket"
    Environment = "test"
  }
}

resource "aws_s3_bucket_public_access_block" "public_test" {
  bucket = aws_s3_bucket.public_test.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "public_test" {
  bucket = aws_s3_bucket.public_test.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.public_test.arn}/*"
      }
    ]
  })

  depends_on = [aws_s3_bucket_public_access_block.public_test]
}
