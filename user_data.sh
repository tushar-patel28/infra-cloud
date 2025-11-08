#!/bin/bash
set -e

echo "=== Starting EC2 user data script ==="

# Create environment file for the application
cat > /opt/csye6225/.env << EOF
# Database Configuration
DB_HOST=${db_host}
DB_PORT=${db_port}
DB_NAME=${db_name}
DB_USER=${db_user}
DB_PASSWORD=${db_password}

# S3 Configuration
S3_BUCKET_NAME=${s3_bucket}
AWS_REGION=${aws_region}

# Application Configuration
APP_PORT=${app_port}
HOST=0.0.0.0

# SNS Configuration
SNS_TOPIC_ARN=${sns_topic_arn}
DOMAIN_NAME=${domain_name}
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