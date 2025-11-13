# CSYE6225 Deployment Checklist

Use this checklist for every deployment to avoid common issues.

## Pre-Deployment

- [ ] All code committed and pushed to GitHub
- [ ] Feature branch merged to main
- [ ] Latest AMI built and shared with target account
- [ ] Secrets exist in Secrets Manager (run verification script)
- [ ] KMS keys exist and are enabled

## Terraform Deployment

### If IAM Policies Changed:
```powershell
# Taint IAM policies to force recreation
terraform taint aws_iam_policy.secrets_manager_access
terraform taint aws_iam_policy.s3_access  # if changed
terraform taint aws_iam_policy.sns_publish  # if changed
```

### Standard Deployment:
```powershell
# 1. Plan
terraform plan -var-file="<env>.tfvars"

# 2. Review changes carefully
# - Check if Launch Template will be recreated
# - Check if IAM policies are being modified
# - Check if ASG will be updated

# 3. Apply
terraform apply -var-file="<env>.tfvars"
```

## Post-Deployment

### If IAM/Launch Template Changed:
```powershell
# Force instance refresh
aws autoscaling start-instance-refresh \
  --auto-scaling-group-name <ASG_NAME> \
  --preferences MinHealthyPercentage=0 \
  --profile <PROFILE>

# Monitor refresh status
aws autoscaling describe-instance-refreshes \
  --auto-scaling-group-name <ASG_NAME> \
  --profile <PROFILE> \
  --query "InstanceRefreshes[0].[Status,PercentageComplete]"
```

### Run Verification Script:
```powershell
.\verify-deployment.ps1 -Profile dev -Domain dev.pateltushar.me
```

### Manual Checks:
- [ ] All targets healthy in target group
- [ ] HTTPS endpoint responding (200 OK)
- [ ] Can create user via API
- [ ] Email verification works
- [ ] Unverified users blocked from protected endpoints
- [ ] CloudWatch logs appearing
- [ ] CloudWatch metrics being sent

## Troubleshooting Commands

### Check Instance Logs (SSH):
```bash
# Cloud-init logs
sudo tail -100 /var/log/cloud-init-output.log

# Application logs
sudo journalctl -u csye6225-webapp -n 50 --no-pager

# Check .env file exists
sudo ls -la /opt/csye6225/.env
```

### Check IAM Permissions:
```powershell
# Get policy document
aws iam get-policy-version \
  --policy-arn <POLICY_ARN> \
  --version-id <VERSION> \
  --profile <PROFILE> \
  --query 'PolicyVersion.Document'
```

### Check Secret Encryption:
```powershell
aws secretsmanager describe-secret \
  --secret-id <SECRET_NAME> \
  --profile <PROFILE> \
  --query 'KmsKeyId'
```

## Common Issues & Solutions

### Issue: "Access to KMS is not allowed"
**Solution:**
1. Verify IAM policy has `kms:Decrypt` for correct key
2. Taint IAM policy: `terraform taint aws_iam_policy.secrets_manager_access`
3. Apply: `terraform apply -var-file="<env>.tfvars"`
4. Force instance refresh

### Issue: Instances unhealthy after deployment
**Solution:**
1. SSH to instance and check `/var/log/cloud-init-output.log`
2. Look for errors in user_data script execution
3. Verify secrets can be retrieved manually
4. Check if .env file was created

### Issue: Database connection refused
**Solution:**
1. Verify RDS is running (not stopped)
2. Check security group allows traffic from EC2 SG
3. Verify .env file has correct DB credentials

## Environment-Specific Notes

### DEV Environment
- Domain: dev.pateltushar.me
- Profile: dev
- ASG: csye6225-vpc-dev-webapp-asg

### DEMO Environment  
- Domain: demo.pateltushar.me
- Profile: demo
- ASG: csye6225-vpc-demo-webapp-asg