# SNS Topic for user verification emails
resource "aws_sns_topic" "user_verification" {
  name = "${var.environment}-user-verification"

  tags = {
    Name        = "${var.environment}-user-verification-topic"
    Environment = var.environment
  }
}

# SNS Topic Policy - Allow EC2 instances to publish
resource "aws_sns_topic_policy" "user_verification_policy" {
  arn = aws_sns_topic.user_verification.arn

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowEC2Publish"
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = [
          "SNS:Publish"
        ]
        Resource = aws_sns_topic.user_verification.arn
      }
    ]
  })
}

# Output SNS Topic ARN
output "sns_topic_arn" {
  description = "ARN of the user verification SNS topic"
  value       = aws_sns_topic.user_verification.arn
}