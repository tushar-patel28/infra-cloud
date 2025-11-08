variable "environment" {
  description = "Environment name (dev or demo)"
  type        = string
}
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "aws_profile" {
  description = "AWS CLI profile to use"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "vpc_name" {
  description = "Name tag for VPC (must be unique for multiple deployments)"
  type        = string
}

variable "subnet_count" {
  description = "Number of subnets to create in each category (public/private)"
  type        = number
  default     = 3

  validation {
    condition     = var.subnet_count > 0 && var.subnet_count <= 10
    error_message = "Subnet count must be between 1 and 10."
  }
}

variable "public_subnet_offset" {
  description = "Starting offset for public subnet CIDR blocks (default: 1)"
  type        = number
  default     = 1
}

variable "private_subnet_offset" {
  description = "Starting offset for private subnet CIDR blocks (default: 11)"
  type        = number
  default     = 11
}

# EC2 Instance Configuration
variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t2.micro"
}

variable "key_pair_name" {
  description = "Name of the EC2 key pair for SSH access"
  type        = string
}

# Application Configuration
variable "application_port" {
  description = "Port on which the application runs"
  type        = number
  default     = 8080
}

variable "ami_id" {
  description = "Specific AMI ID to use (leave empty to use latest)"
  type        = string
  default     = ""
}

variable "ami_owner_id" {
  type        = string
  description = "Account ID that owns the AMI"
}

# Database Configuration
variable "db_name" {
  description = "Name of the database to create"
  type        = string
  default     = "csye6225"
}

variable "db_username" {
  description = "Master username for the database"
  type        = string
  default     = "csye6225"
  sensitive   = true
}
variable "domain_name" {
  description = "Domain name for the application (e.g., dev.pateltushar.me or demo.pateltushar.me)"
  type        = string
}

variable "sendgrid_api_key" {
  description = "SendGrid API key for sending emails"
  type        = string
  sensitive   = true
}

# Optional: SSL Certificate ARN for HTTPS (uncomment if needed)
# variable "ssl_certificate_arn" {
#   description = "ARN of the SSL certificate for HTTPS"
#   type        = string
#   default     = ""
# }