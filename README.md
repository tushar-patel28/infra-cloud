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
## Avoiding Common Deployment Issues

### ⚠️ CRITICAL: Always run verification after IAM changes

If you modify IAM policies or Secrets Manager configuration:

1. **Taint IAM policy:**
```bash
   terraform taint aws_iam_policy.secrets_manager_access
```

2. **Apply changes:**
```bash
   terraform apply -var-file="dev.tfvars"
```

3. **Force instance refresh:**
```bash
   aws autoscaling start-instance-refresh \
     --auto-scaling-group-name csye6225-vpc-dev-webapp-asg \
     --preferences MinHealthyPercentage=0 \
     --profile dev
```

4. **Run verification script:**
```bash
   .\verify-deployment.ps1 -Profile dev -Domain dev.pateltushar.me
```

### Known Issue: "Access to KMS is not allowed"

This happens when IAM permissions don't propagate to running instances. Always follow the 4-step process above when changing IAM policies.