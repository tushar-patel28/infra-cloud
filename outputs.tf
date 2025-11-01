# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "vpc_arn" {
  description = "ARN of the VPC"
  value       = aws_vpc.main.arn
}

# Internet Gateway Outputs
output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.main.id
}

# Subnet Outputs
output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = aws_subnet.private[*].id
}

output "public_subnet_cidrs" {
  description = "List of CIDR blocks of public subnets"
  value       = aws_subnet.public[*].cidr_block
}

output "private_subnet_cidrs" {
  description = "List of CIDR blocks of private subnets"
  value       = aws_subnet.private[*].cidr_block
}

# Route Table Outputs
output "public_route_table_id" {
  description = "ID of public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_id" {
  description = "ID of private route table"
  value       = aws_route_table.private.id
}

# Availability Zone Outputs
output "availability_zones_used" {
  description = "List of availability zones used for subnets"
  value       = distinct([for subnet in aws_subnet.public : subnet.availability_zone])
}

output "availability_zones_count" {
  description = "Number of availability zones available in the region"
  value       = length(data.aws_availability_zones.available.names)
}

# Configuration Outputs
output "region" {
  description = "AWS region"
  value       = var.aws_region
}

output "subnet_count" {
  description = "Number of subnets created (public and private each)"
  value       = var.subnet_count
}

# Security Group Outputs
output "load_balancer_security_group_id" {
  description = "ID of the load balancer security group"
  value       = aws_security_group.load_balancer.id
}

output "load_balancer_security_group_name" {
  description = "Name of the load balancer security group"
  value       = aws_security_group.load_balancer.name
}

output "application_security_group_id" {
  description = "ID of the application security group"
  value       = aws_security_group.application.id
}

output "application_security_group_name" {
  description = "Name of the application security group"
  value       = aws_security_group.application.name
}

output "database_security_group_id" {
  description = "ID of the database security group"
  value       = aws_security_group.database.id
}

output "database_security_group_name" {
  description = "Name of the database security group"
  value       = aws_security_group.database.name
}

# EC2 Instance Outputs
# output "ec2_instance_id" {
#   description = "ID of the EC2 instance"
#   value       = aws_instance.web_app.id
# }

# output "ec2_instance_public_ip" {
#   description = "Public IP address of the EC2 instance"
#   value       = aws_instance.web_app.public_ip
# }

# output "ec2_instance_public_dns" {
#   description = "Public DNS name of the EC2 instance"
#   value       = aws_instance.web_app.public_dns
# }

# output "ec2_instance_private_ip" {
#   description = "Private IP address of the EC2 instance"
#   value       = aws_instance.web_app.private_ip
# }

# AMI Information
output "ami_id" {
  description = "AMI ID used for the EC2 instance"
  value       = var.ami_id != "" ? var.ami_id : data.aws_ami.webapp[0].id
}

output "ami_name" {
  description = "Name of the AMI used"
  value       = var.ami_id != "" ? var.ami_id : data.aws_ami.webapp[0].name
}

# Application Access Information
# output "application_url" {
#   description = "URL to access the application"
#   value       = "http://${aws_instance.web_app.public_ip}:${var.application_port}"
# }

# output "ssh_command" {
#   description = "SSH command to connect to the instance"
#   value       = "ssh -i ~/.ssh/${var.key_pair_name}.pem ubuntu@${aws_instance.web_app.public_ip}"
# }

# RDS Outputs
output "rds_endpoint" {
  description = "RDS instance endpoint"
  value       = aws_db_instance.main.endpoint
}

output "rds_address" {
  description = "RDS instance hostname"
  value       = aws_db_instance.main.address
}

output "rds_port" {
  description = "RDS instance port"
  value       = aws_db_instance.main.port
}

output "rds_database_name" {
  description = "Name of the database"
  value       = aws_db_instance.main.db_name
}

# S3 Bucket Outputs
output "s3_bucket_name" {
  description = "Name of the S3 bucket for image storage"
  value       = aws_s3_bucket.webapp_images.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket"
  value       = aws_s3_bucket.webapp_images.arn
}

# IAM Outputs
output "ec2_iam_role_name" {
  description = "Name of the IAM role attached to EC2"
  value       = aws_iam_role.ec2_s3_access.name
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role attached to EC2"
  value       = aws_iam_role.ec2_s3_access.arn
}

# Load Balancer Outputs
output "load_balancer_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.application.arn
}

output "load_balancer_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.application.dns_name
}

output "load_balancer_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = aws_lb.application.zone_id
}

output "target_group_arn" {
  description = "ARN of the target group"
  value       = aws_lb_target_group.webapp.arn
}

# Route 53 Outputs
output "domain_name" {
  description = "Domain name for the application"
  value       = var.domain_name
}

output "application_endpoint" {
  description = "Full URL to access the application"
  value       = "http://${var.domain_name}"
}

# Auto Scaling Group Outputs
output "autoscaling_group_id" {
  description = "ID of the Auto Scaling Group"
  value       = aws_autoscaling_group.webapp.id
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group"
  value       = aws_autoscaling_group.webapp.name
}

output "autoscaling_group_arn" {
  description = "ARN of the Auto Scaling Group"
  value       = aws_autoscaling_group.webapp.arn
}

output "launch_template_id" {
  description = "ID of the Launch Template"
  value       = aws_launch_template.webapp.id
}

output "launch_template_latest_version" {
  description = "Latest version of the Launch Template"
  value       = aws_launch_template.webapp.latest_version
}

# Auto Scaling Policy Outputs
output "scale_up_policy_arn" {
  description = "ARN of the scale up policy"
  value       = aws_autoscaling_policy.scale_up.arn
}

output "scale_down_policy_arn" {
  description = "ARN of the scale down policy"
  value       = aws_autoscaling_policy.scale_down.arn
}