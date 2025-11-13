# Data source to get available AZs in the current region
data "aws_availability_zones" "available" {
  state = "available"
}

# Data source to get the latest custom AMI
data "aws_ami" "webapp" {
  count       = var.ami_id == "" ? 1 : 0
  most_recent = true
  owners      = [var.aws_profile == "demo" ? var.ami_owner_id : "self"]

  filter {
    name   = "name"
    values = ["csye6225-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# Data source to find SSL certificate by domain name
data "aws_acm_certificate" "ssl_cert" {
  domain      = var.domain_name
  statuses    = ["ISSUED"]
  most_recent = true
}

# Data source to get SendGrid API key from Secrets Manager
data "aws_secretsmanager_secret" "sendgrid" {
  name = "${var.environment}-sendgrid-api-key"
}

data "aws_secretsmanager_secret_version" "sendgrid" {
  secret_id = data.aws_secretsmanager_secret.sendgrid.id
}