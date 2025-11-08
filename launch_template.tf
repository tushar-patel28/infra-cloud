# Launch Template for Auto Scaling Group
resource "aws_launch_template" "webapp" {
  name          = "csye6225_asg"
  description   = "Launch template for web application auto scaling group"
  image_id      = var.ami_id != "" ? var.ami_id : data.aws_ami.webapp[0].id
  instance_type = var.instance_type
  key_name      = var.key_pair_name

  # Network configuration
  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.application.id]
    delete_on_termination       = true
  }

  # IAM instance profile
  iam_instance_profile {
    name = aws_iam_instance_profile.ec2_profile.name
  }

  # Root volume configuration
  block_device_mappings {
    device_name = "/dev/sda1"

    ebs {
      volume_size           = 25
      volume_type           = "gp2"
      delete_on_termination = true
      encrypted             = true
    }
  }

  # User data to configure application with RDS and S3
  user_data = base64encode(templatefile("${path.module}/user_data.sh", {
    db_host       = aws_db_instance.main.address
    db_port       = aws_db_instance.main.port
    db_name       = var.db_name
    db_user       = var.db_username
    db_password   = random_password.db_password.result
    s3_bucket     = aws_s3_bucket.webapp_images.id
    aws_region    = var.aws_region
    app_port      = var.application_port
    sns_topic_arn = aws_sns_topic.user_verification.arn
    domain_name   = var.domain_name
  }))

  # Disable detailed monitoring to save costs
  monitoring {
    enabled = true
  }

  # Tag specifications for instances launched from this template
  tag_specifications {
    resource_type = "instance"
    tags = merge(
      local.common_tags,
      {
        Name = "${var.vpc_name}-webapp-asg-instance"
      }
    )
  }

  tag_specifications {
    resource_type = "volume"
    tags = merge(
      local.common_tags,
      {
        Name = "${var.vpc_name}-webapp-asg-volume"
      }
    )
  }

  # Ensure RDS is created before launch template
  depends_on = [aws_db_instance.main]

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-launch-template"
    }
  )
}