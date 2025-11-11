# Generate UUID for S3 bucket name
resource "random_uuid" "s3_bucket_name" {}

# S3 Bucket for storing product images
resource "aws_s3_bucket" "webapp_images" {
  bucket        = random_uuid.s3_bucket_name.result
  force_destroy = true # Allows Terraform to delete non-empty bucket

  tags = merge(
    local.common_tags,
    {
      Name    = "csye6225-webapp-images"
      Purpose = "Product Image Storage"
    }
  )
}

# Enable KMS encryption for S3 bucket
resource "aws_s3_bucket_server_side_encryption_configuration" "webapp_images" {
  bucket = aws_s3_bucket.webapp_images.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.s3.arn
    }
    bucket_key_enabled = true
  }
}

# Block all public access to the bucket
resource "aws_s3_bucket_public_access_block" "webapp_images" {
  bucket = aws_s3_bucket.webapp_images.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle policy to transition objects to STANDARD_IA after 30 days
resource "aws_s3_bucket_lifecycle_configuration" "webapp_images" {
  bucket = aws_s3_bucket.webapp_images.id

  rule {
    id     = "transition-to-standard-ia"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }
  }
}