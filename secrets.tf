# Secret for Database Password
resource "aws_secretsmanager_secret" "db_password" {
  name                    = "${var.environment}-db-password"
  description             = "Database password for RDS instance"
  kms_key_id              = aws_kms_key.secrets.id
  recovery_window_in_days = 0 # Immediate deletion for dev/demo purposes

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-db-password-secret"
      Purpose = "RDS Database Credentials"
    }
  )
}

resource "aws_secretsmanager_secret_version" "db_password" {
  secret_id = aws_secretsmanager_secret.db_password.id
  secret_string = jsonencode({
    username = var.db_username
    password = random_password.db_password.result
    host     = aws_db_instance.main.address
    port     = aws_db_instance.main.port
    dbname   = var.db_name
  })
}

# Note: SendGrid API key secret is now managed manually outside Terraform
# This prevents the API key from being stored in tfvars or code
# 
# To create the secret manually (one-time setup):
# 
# For DEV:
# aws secretsmanager create-secret \
#   --name dev-sendgrid-api-key \
#   --description "SendGrid API key for email service" \
#   --secret-string '{"api_key":"YOUR_SENDGRID_API_KEY"}' \
#   --kms-key-id $(aws kms describe-key --key-id alias/dev-secrets-key --profile dev --query 'KeyMetadata.KeyId' --output text) \
#   --region us-east-1 \
#   --profile dev
#
# For DEMO:
# aws secretsmanager create-secret \
#   --name demo-sendgrid-api-key \
#   --description "SendGrid API key for email service" \
#   --secret-string '{"api_key":"YOUR_SENDGRID_API_KEY"}' \
#   --kms-key-id $(aws kms describe-key --key-id alias/demo-secrets-key --profile demo --query 'KeyMetadata.KeyId' --output text) \
#   --region us-east-1 \
#   --profile demo