# Public Subnets with IPv6
resource "aws_subnet" "public" {
  count                           = var.subnet_count
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = cidrsubnet(var.vpc_cidr, 8, var.public_subnet_offset + count.index)
  ipv6_cidr_block                 = cidrsubnet(aws_vpc.main.ipv6_cidr_block, 8, var.public_subnet_offset + count.index)
  availability_zone               = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  map_public_ip_on_launch         = true
  assign_ipv6_address_on_creation = true

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-public-subnet-${count.index + 1}"
      Type = "Public"
    }
  )
}

# Private Subnets with IPv6
resource "aws_subnet" "private" {
  count                           = var.subnet_count
  vpc_id                          = aws_vpc.main.id
  cidr_block                      = cidrsubnet(var.vpc_cidr, 8, var.private_subnet_offset + count.index)
  ipv6_cidr_block                 = cidrsubnet(aws_vpc.main.ipv6_cidr_block, 8, var.private_subnet_offset + count.index)
  availability_zone               = data.aws_availability_zones.available.names[count.index % length(data.aws_availability_zones.available.names)]
  assign_ipv6_address_on_creation = true

  tags = merge(
    local.common_tags,
    {
      Name = "${var.vpc_name}-private-subnet-${count.index + 1}"
      Type = "Private"
    }
  )
}