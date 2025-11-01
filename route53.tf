# Data source to get the hosted zone for the subdomain
data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

# A Record (Alias) pointing to Application Load Balancer
resource "aws_route53_record" "webapp" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.domain_name
  type    = "A"

  alias {
    name                   = aws_lb.application.dns_name
    zone_id                = aws_lb.application.zone_id
    evaluate_target_health = true
  }
}