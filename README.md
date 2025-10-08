# AWS Infrastructure with Terraform

This repository contains Terraform configurations for AWS networking infrastructure including VPC, subnets, Internet Gateway, and route tables.

## AWS Resources Created

- **VPC** with DNS support enabled
- **3 Public Subnets** (one per availability zone)
- **3 Private Subnets** (one per availability zone)
- **Internet Gateway** attached to VPC
- **Public Route Table** with route to Internet Gateway
- **Private Route Table** for private subnets
- **Route Table Associations** for all subnets

terraform init

terraform fmt -recursive
terraform validate
