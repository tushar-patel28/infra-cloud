#!/bin/bash
set -e

echo "=== Starting EC2 user data script ==="

# Install jq if not present (needed for JSON parsing)
if ! command -v jq &> /dev/null; then
    echo "Installing jq..."
    apt-get update -y
    apt-get install -y jq
    echo "jq installed successfully"
fi

# Fetch database credentials from Secrets Manager
echo "Fetching database credentials from Secrets Manager..."
DB_SECRET=$(aws secretsmanager get-secret-value \
    --secret-id ${db_secret_arn} \
    --region ${aws_region} \
    --query SecretString \
    --output text)

# Parse JSON secrets
DB_HOST=$(echo $DB_SECRET | jq -r '.host')
DB_PORT=$(echo $DB_SECRET | jq -r '.port')
DB_NAME=$(echo $DB_SECRET | jq -r '.dbname')
DB_USER=$(echo $DB_SECRET | jq -r '.username')
DB_PASSWORD=$(echo $DB_SECRET | jq -r '.password')

echo "Database credentials retrieved successfully"

# Fetch SendGrid API key from Secrets Manager
echo "Fetching SendGrid API key from Secrets Manager..."
SENDGRID_SECRET=$(aws secretsmanager get-secret-value \
    --secret-id ${sendgrid_secret_arn} \
    --region ${aws_region} \
    --query SecretString \
    --output text)

SENDGRID_API_KEY=$(echo $SENDGRID_SECRET | jq -r '.api_key')

echo "SendGrid API key retrieved successfully"

# Create environment file for the application
cat > /opt/csye6225/.env << EOF
# Database Configuration
DB_HOST=$DB_HOST
DB_PORT=$DB_PORT
DB_NAME=$DB_NAME
DB_USER=$DB_USER
DB_PASSWORD=$DB_PASSWORD

# S3 Configuration
S3_BUCKET_NAME=${s3_bucket}
AWS_REGION=${aws_region}

# Application Configuration
APP_PORT=${app_port}
HOST=0.0.0.0

# SNS Configuration
SNS_TOPIC_ARN=${sns_topic_arn}
DOMAIN_NAME=${domain_name}

# SendGrid Configuration
SENDGRID_API_KEY=$SENDGRID_API_KEY
EOF

# Set proper permissions
chown csye6225:csye6225 /opt/csye6225/.env
chmod 600 /opt/csye6225/.env

echo "Environment file created and configured"

# Start CloudWatch Agent with configuration
echo "Starting CloudWatch Agent..."
sudo /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
    -a fetch-config \
    -m ec2 \
    -s \
    -c file:/opt/aws/amazon-cloudwatch-agent/etc/cloudwatch-config.json

echo "CloudWatch Agent started"

# Restart the application service
echo "Starting application service..."
systemctl daemon-reload
systemctl restart csye6225-webapp.service
systemctl enable csye6225-webapp.service

# Verify services are running
echo "Verifying services..."
systemctl status amazon-cloudwatch-agent.service --no-pager || true
systemctl status csye6225-webapp.service --no-pager || true

echo "=== User data script completed ==="