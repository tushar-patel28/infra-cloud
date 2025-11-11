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

# Secret for SendGrid API Key
resource "aws_secretsmanager_secret" "sendgrid" {
  name                    = "${var.environment}-sendgrid-api-key"
  description             = "SendGrid API key for email service"
  kms_key_id              = aws_kms_key.secrets.id
  recovery_window_in_days = 0 # Immediate deletion for dev/demo purposes

  tags = merge(
    local.common_tags,
    {
      Name    = "${var.vpc_name}-sendgrid-secret"
      Purpose = "Email Service Credentials"
    }
  )
}

resource "aws_secretsmanager_secret_version" "sendgrid" {
  secret_id = aws_secretsmanager_secret.sendgrid.id
  secret_string = jsonencode({
    api_key = var.sendgrid_api_key
  })
}