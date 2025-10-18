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

# Attach policy to role
resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.ec2_s3_access.name
  policy_arn = aws_iam_policy.s3_access.arn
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