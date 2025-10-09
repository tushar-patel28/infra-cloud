# Local values for computed or reused values
locals {
  # Common tags for all resources
  common_tags = {
    Project     = "CSYE6225"
    Environment = terraform.workspace
    ManagedBy   = "Terraform"
  }

  # VPC name with workspace suffix for multi-environment support
  vpc_name_full = "${var.vpc_name}-${terraform.workspace}"

  # Availability zones to use (limit to subnet_count if more AZs available)
  azs_to_use = slice(
    data.aws_availability_zones.available.names,
    0,
    min(length(data.aws_availability_zones.available.names), var.subnet_count)
  )
}