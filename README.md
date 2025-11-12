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

## SSL Certificate Configuration

### DEV Environment
- **Certificate Provider:** AWS Certificate Manager (ACM)
- **Domain:** dev.pateltushar.me
- **Validation Method:** DNS (Route 53)

### DEMO Environment
- **Certificate Provider:** Namecheap (PositiveSSL)
- **Domain:** demo.pateltushar.me
- **Validation Method:** DNS (Route 53)

### Import Command for DEMO Certificate:
```bash
aws acm import-certificate \
  --certificate fileb://demo_pateltushar_me.crt \
  --private-key fileb://demo.pateltushar.me.key \
  --certificate-chain fileb://demo_pateltushar_me.ca-bundle \
  --region us-east-1 \
  --profile demo
```