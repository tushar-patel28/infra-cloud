# # EC2 Instance for Web Application
# resource "aws_instance" "web_app" {
#   ami                    = var.ami_id != "" ? var.ami_id : data.aws_ami.webapp[0].id
#   instance_type          = var.instance_type
#   subnet_id              = aws_subnet.public[0].id
#   vpc_security_group_ids = [aws_security_group.application.id]
#   key_name               = var.key_pair_name
#   iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name

#   # Root volume configuration
#   root_block_device {
#     volume_size           = 25
#     volume_type           = "gp2"
#     delete_on_termination = true
#   }

#   # User data to configure application with RDS and S3
#   user_data = templatefile("${path.module}/user_data.sh", {
#     db_host     = aws_db_instance.main.address
#     db_port     = aws_db_instance.main.port
#     db_name     = var.db_name
#     db_user     = var.db_username
#     db_password = random_password.db_password.result
#     s3_bucket   = aws_s3_bucket.webapp_images.id
#     aws_region  = var.aws_region
#     app_port    = var.application_port
#   })

#   # Disable accidental termination protection
#   disable_api_termination = false

#   # Ensure RDS is created before EC2
#   depends_on = [aws_db_instance.main]

#   tags = merge(
#     local.common_tags,
#     {
#       Name = "${var.vpc_name}-webapp-instance"
#     }
#   )
# }