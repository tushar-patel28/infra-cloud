# IAM Role for EC2 Instance
resource "aws_iam_role" "ec2_s3_access" {
  name = "${var.vpc_name}-ec2-s3-access-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-ec2-s3-access-role"
    }
  )
}

# IAM Policy for S3 Access
resource "aws_iam_policy" "s3_access" {
  name        = "${var.vpc_name}-s3-access-policy"
  description = "Policy to allow EC2 instance to access S3 bucket for image storage"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.webapp_images.arn,
          "${aws_s3_bucket.webapp_images.arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:Encrypt",
          "kms:GenerateDataKey"
        ]
        Resource = aws_kms_key.s3.arn
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-s3-access-policy"
    }
  )
}

# IAM Policy for CloudWatch Agent
resource "aws_iam_policy" "cloudwatch_agent" {
  name        = "${var.vpc_name}-cloudwatch-agent-policy"
  description = "Policy to allow EC2 instance to send logs and metrics to CloudWatch"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:PutMetricData",
          "ec2:DescribeVolumes",
          "ec2:DescribeTags",
          "logs:PutLogEvents",
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:DescribeLogStreams",
          "logs:DescribeLogGroups"
        ]
        Resource = "*"
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-cloudwatch-agent-policy"
    }
  )
}

# IAM Policy for SNS Publish
resource "aws_iam_policy" "sns_publish" {
  name        = "${var.vpc_name}-sns-publish-policy"
  description = "Policy to allow EC2 instance to publish messages to SNS topic"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sns:Publish"
        ]
        Resource = aws_sns_topic.user_verification.arn
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-sns-publish-policy"
    }
  )
}

# IAM Policy for Secrets Manager Access
resource "aws_iam_policy" "secrets_manager_access" {
  name        = "${var.vpc_name}-secrets-manager-policy"
  description = "Policy to allow EC2 instance to retrieve secrets from Secrets Manager"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = [
          aws_secretsmanager_secret.db_password.arn,
          data.aws_secretsmanager_secret.sendgrid.arn
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey"
        ]
        Resource = aws_kms_key.secrets.arn
      }
    ]
  })

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-secrets-manager-policy"
    }
  )
}

# Attach S3 policy to role
resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.ec2_s3_access.name
  policy_arn = aws_iam_policy.s3_access.arn
}

# Attach CloudWatch policy to role
resource "aws_iam_role_policy_attachment" "cloudwatch_agent" {
  role       = aws_iam_role.ec2_s3_access.name
  policy_arn = aws_iam_policy.cloudwatch_agent.arn
}

# Attach SNS policy to role
resource "aws_iam_role_policy_attachment" "sns_publish" {
  role       = aws_iam_role.ec2_s3_access.name
  policy_arn = aws_iam_policy.sns_publish.arn
}

# Attach Secrets Manager policy to role
resource "aws_iam_role_policy_attachment" "secrets_manager_access" {
  role       = aws_iam_role.ec2_s3_access.name
  policy_arn = aws_iam_policy.secrets_manager_access.arn
}

# Instance Profile for EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "${var.vpc_name}-ec2-instance-profile"
  role = aws_iam_role.ec2_s3_access.name

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-ec2-instance-profile"
    }
  )
}