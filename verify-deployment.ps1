# Deployment Verification Script for CSYE6225
# Usage: .\verify-deployment.ps1 -Profile dev -Domain dev.pateltushar.me

param(
    [Parameter(Mandatory=$true)]
    [string]$Profile,
    
    [Parameter(Mandatory=$true)]
    [string]$Domain
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "CSYE6225 Deployment Verification" -ForegroundColor Cyan
Write-Host "Profile: $Profile | Domain: $Domain" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Check IAM Policy Exists and Has Correct Permissions
Write-Host "`n[1/8] Checking IAM Secrets Manager Policy..." -ForegroundColor Yellow
$policyArn = aws iam list-policies --profile $Profile --query "Policies[?contains(PolicyName, 'secrets-manager-policy')].Arn" --output text
if ($policyArn) {
    $policy = aws iam get-policy-version --policy-arn $policyArn --version-id $(aws iam get-policy --policy-arn $policyArn --profile $Profile --query 'Policy.DefaultVersionId' --output text) --profile $Profile --query 'PolicyVersion.Document' --output json | ConvertFrom-Json
    $hasKMS = $policy.Statement | Where-Object { $_.Action -contains "kms:Decrypt" }
    if ($hasKMS) {
        Write-Host "  ✓ IAM policy exists with KMS decrypt permissions" -ForegroundColor Green
    } else {
        Write-Host "  ✗ IAM policy missing KMS decrypt permissions!" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "  ✗ Secrets Manager IAM policy not found!" -ForegroundColor Red
    exit 1
}

# 2. Check SendGrid Secret Exists and Has KMS Encryption
Write-Host "`n[2/8] Checking SendGrid Secret..." -ForegroundColor Yellow
$secretName = "$Profile-sendgrid-api-key"
try {
    $secretKms = aws secretsmanager describe-secret --secret-id $secretName --profile $Profile --query 'KmsKeyId' --output text
    if ($secretKms -and $secretKms -ne "None") {
        Write-Host "  ✓ SendGrid secret exists with KMS encryption: $secretKms" -ForegroundColor Green
    } else {
        Write-Host "  ✗ SendGrid secret not encrypted with KMS!" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "  ✗ SendGrid secret not found!" -ForegroundColor Red
    exit 1
}

# 3. Check KMS Key Matches IAM Policy
Write-Host "`n[3/8] Verifying KMS Key Match..." -ForegroundColor Yellow
$policyKms = ($policy.Statement | Where-Object { $_.Action -contains "kms:Decrypt" }).Resource -replace "arn:aws:kms:.*:key/", ""
if ($policyKms -eq $secretKms) {
    Write-Host "  ✓ KMS keys match: $secretKms" -ForegroundColor Green
} else {
    Write-Host "  ✗ KMS key mismatch! Policy: $policyKms | Secret: $secretKms" -ForegroundColor Red
    exit 1
}

# 4. Check Auto Scaling Group Exists
Write-Host "`n[4/8] Checking Auto Scaling Group..." -ForegroundColor Yellow
$asgName = aws autoscaling describe-auto-scaling-groups --profile $Profile --query "AutoScalingGroups[?contains(AutoScalingGroupName, '$Profile')].AutoScalingGroupName" --output text
if ($asgName) {
    Write-Host "  ✓ ASG found: $asgName" -ForegroundColor Green
} else {
    Write-Host "  ✗ Auto Scaling Group not found!" -ForegroundColor Red
    exit 1
}

# 5. Check Instance Count
Write-Host "`n[5/8] Checking Running Instances..." -ForegroundColor Yellow
$instances = aws ec2 describe-instances --filters "Name=tag:Name,Values=*webapp-asg-instance*" "Name=instance-state-name,Values=running" --profile $Profile --query "Reservations[*].Instances[*].InstanceId" --output text
$instanceCount = ($instances -split "\s+").Count
if ($instanceCount -ge 3) {
    Write-Host "  ✓ $instanceCount instances running" -ForegroundColor Green
} else {
    Write-Host "  ✗ Only $instanceCount instances running (expected 3+)" -ForegroundColor Red
}

# 6. Check Target Health
Write-Host "`n[6/8] Checking Target Group Health..." -ForegroundColor Yellow
$tgArn = aws elbv2 describe-target-groups --profile $Profile --query "TargetGroups[?contains(TargetGroupName, '$Profile')].TargetGroupArn" --output text
$healthStatus = aws elbv2 describe-target-health --target-group-arn $tgArn --profile $Profile --query "TargetHealthDescriptions[*].TargetHealth.State" --output text
$healthyCount = ($healthStatus -split "\s+" | Where-Object { $_ -eq "healthy" }).Count
$totalCount = ($healthStatus -split "\s+").Count

if ($healthyCount -eq $totalCount -and $healthyCount -gt 0) {
    Write-Host "  ✓ All $healthyCount targets healthy" -ForegroundColor Green
} else {
    Write-Host "  ✗ Only $healthyCount/$totalCount targets healthy" -ForegroundColor Red
    Write-Host "  Unhealthy instances may need time or troubleshooting" -ForegroundColor Yellow
}

# 7. Check HTTPS Endpoint
Write-Host "`n[7/8] Testing HTTPS Endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "https://$Domain/healthz" -Method GET -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✓ HTTPS endpoint responding (200 OK)" -ForegroundColor Green
    } else {
        Write-Host "  ✗ HTTPS endpoint returned: $($response.StatusCode)" -ForegroundColor Red
    }
} catch {
    Write-Host "  ✗ HTTPS endpoint not accessible: $($_.Exception.Message)" -ForegroundColor Red
}

# 8. Check IPv6 Support
Write-Host "`n[8/8] Checking IPv6 DNS Records..." -ForegroundColor Yellow
$aaaaRecord = nslookup -type=AAAA $Domain 2>$null | Select-String "AAAA"
if ($aaaaRecord) {
    Write-Host "  ✓ IPv6 (AAAA) record exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ IPv6 (AAAA) record not found" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Verification Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan