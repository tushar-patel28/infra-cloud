# Application Load Balancer
resource "aws_lb" "application" {
  name               = "${var.vpc_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.load_balancer.id]
  subnets            = aws_subnet.public[*].id

  enable_deletion_protection       = false
  enable_http2                     = true
  enable_cross_zone_load_balancing = true

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-application-lb"
    }
  )
}

# Target Group for Web Application
resource "aws_lb_target_group" "webapp" {
  name     = "${var.vpc_name}-webapp-tg"
  port     = var.application_port
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id

  # Health check configuration
  health_check {
    enabled             = true
    healthy_threshold   = 2
    unhealthy_threshold = 2
    timeout             = 5
    interval            = 30
    path                = "/healthz"
    protocol            = "HTTP"
    matcher             = "200"
  }

  # Deregistration delay
  deregistration_delay = 30

  # Stickiness configuration (optional)
  stickiness {
    enabled = false
    type    = "lb_cookie"
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-webapp-target-group"
    }
  )
}

# HTTP Listener (Port 80)
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.application.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.webapp.arn
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-http-listener"
    }
  )
}

# HTTPS Listener (Port 443) - Optional, uncomment if you add SSL certificate
# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.application.arn
#   port              = 443
#   protocol          = "HTTPS"
#   ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
#   certificate_arn   = var.ssl_certificate_arn
#
#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.webapp.arn
#   }
#
#   tags = merge(
#     local.common_tags,
#     {
#       Name = "${var.vpc_name}-https-listener"
#     }
#   )
# }