# EC2 Instance for Web Application
resource "aws_instance" "web_app" {
  ami                    = data.aws_ami.webapp.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public[0].id
  vpc_security_group_ids = [aws_security_group.application.id]
  key_name               = var.key_pair_name

  # Root volume configuration
  root_block_device {
    volume_size           = 25
    volume_type           = "gp2"
    delete_on_termination = true
  }

  # Disable accidental termination protection
  disable_api_termination = false

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-webapp-instance"
    }
  )
}