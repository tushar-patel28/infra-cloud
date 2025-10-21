#!/bin/bash
set -e

# Create environment file for the application
cat > /opt/csye6225/.env << 'ENVEOF'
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
ENVEOF

# Set proper permissions
chown csye6225:csye6225 /opt/csye6225/.env
chmod 600 /opt/csye6225/.env

# Restart the application service
systemctl daemon-reload
systemctl restart csye6225-webapp.service
systemctl enable csye6225-webapp.service