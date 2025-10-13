# Data source to get available AZs in the current region
data "aws_availability_zones" "available" {
  state = "available"
}

# Data source to get the latest custom AMI
data "aws_ami" "webapp" {
  most_recent = true
  owners      = ["self"]

  filter {
    name   = "name"
    values = ["csye6225-*"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}