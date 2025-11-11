# Data source to get current AWS account ID
data "aws_caller_identity" "current" {}

# KMS Key for EC2 EBS Volumes
resource "aws_kms_key" "ec2" {
  description             = "KMS key for EC2 EBS volume encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  rotation_period_in_days = 90

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "Enable IAM User Permissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "Allow service-linked role use of the customer managed key"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*",
          "kms:CreateGrant",
          "kms:DescribeKey"
        ]
        Resource = "*"
      },
      {
        Sid    = "Allow attachment of persistent resources"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/aws-service-role/autoscaling.amazonaws.com/AWSServiceRoleForAutoScaling"
        }
        Action = [
          "kms:CreateGrant"
        ]
        Resource = "*"
        Condition = {
          Bool = {
            "kms:GrantIsForAWSResource" = "true"
          }
        }
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-ec2-kms-key"
      Purpose = "EC2 EBS Encryption"
    }
  )
}

resource "aws_kms_alias" "ec2" {
  name          = "alias/${var.environment}-ec2-key"
  target_key_id = aws_kms_key.ec2.key_id
}

# KMS Key for RDS Database
resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS database encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  rotation_period_in_days = 90

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-rds-kms-key"
      Purpose = "RDS Database Encryption"
    }
  )
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.environment}-rds-key"
  target_key_id = aws_kms_key.rds.key_id
}

# KMS Key for S3 Bucket
resource "aws_kms_key" "s3" {
  description             = "KMS key for S3 bucket encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  rotation_period_in_days = 90

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-s3-kms-key"
      Purpose = "S3 Bucket Encryption"
    }
  )
}

resource "aws_kms_alias" "s3" {
  name          = "alias/${var.environment}-s3-key"
  target_key_id = aws_kms_key.s3.key_id
}

# KMS Key for Secrets Manager
resource "aws_kms_key" "secrets" {
  description             = "KMS key for Secrets Manager encryption"
  deletion_window_in_days = 10
  enable_key_rotation     = true
  rotation_period_in_days = 90

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-secrets-kms-key"
      Purpose = "Secrets Manager Encryption"
    }
  )
}

resource "aws_kms_alias" "secrets" {
  name          = "alias/${var.environment}-secrets-key"
  target_key_id = aws_kms_key.secrets.key_id
}