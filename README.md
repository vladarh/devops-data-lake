# AWS Data Lake - DevOps Portfolio Project

Production-ready Data Lake infrastructure demonstrating DevOps/SRE best practices.

## Architecture

```
┌────────────────────────────────────────────────────────────────────┐
│                           AWS Cloud                                │
├────────────────────────────────────────────────────────────────────┤
│                                                                    │
│   ┌──────────────┐    ┌──────────────┐    ┌──────────────┐        │
│   │   S3 Raw     │───▶│ S3 Processed │───▶│  S3 Curated  │        │
│   │  (encrypted) │    │  (encrypted) │    │  (encrypted) │        │
│   └──────┬───────┘    └──────────────┘    └──────────────┘        │
│          │                                                         │
│          ▼                                                         │
│   ┌──────────────┐         ┌──────────────┐                       │
│   │ Glue Crawler │────────▶│ Glue Catalog │                       │
│   └──────────────┘         └──────┬───────┘                       │
│                                   │                                │
│                                   ▼                                │
│   ┌──────────────┐         ┌──────────────┐    ┌──────────────┐   │
│   │    Athena    │◀────────│  Workgroup   │    │  CloudWatch  │   │
│   │   (Query)    │         │              │    │  Dashboard   │   │
│   └──────────────┘         └──────────────┘    └──────────────┘   │
│                                                                    │
└────────────────────────────────────────────────────────────────────┘
```

## DevOps Practices Demonstrated

| Practice | Implementation |
|----------|---------------|
| Infrastructure as Code | Terraform with reusable modules |
| Remote State | S3 + DynamoDB locking |
| CI/CD | GitHub Actions with security scanning |
| Security | KMS encryption, least privilege IAM |
| Monitoring | CloudWatch dashboards & alerts |
| Cost Control | AWS Budgets, lifecycle policies |
| Multi-Environment | Separated dev/prod configs |

## Quick Start

### 1. Deploy Backend (one time)
```bash
cd backend-bootstrap
terraform init
terraform apply
```

### 2. Configure Email
```bash
# Edit environments/dev/terraform.tfvars
# Change CHANGE_ME@example.com to your email
```

### 3. Deploy Data Lake
```bash
cd environments/dev
terraform init
terraform apply
```

### 4. Test
```bash
./scripts/test-data.sh
```

## Cost Estimate

| Resource | Monthly Cost |
|----------|-------------|
| S3 (10GB) | ~$0.25 |
| Glue Crawler | ~$0.44/run |
| Athena | $5/TB scanned |
| CloudWatch | ~$3 |
| **Total (dev)** | **~$5-15** |

## Skills Demonstrated

- ✅ Terraform modules & remote state
- ✅ AWS: S3, Glue, Athena, CloudWatch, IAM
- ✅ Security best practices
- ✅ CI/CD pipelines
- ✅ Monitoring & alerting
- ✅ Cost optimization
- ✅ Documentation

## Author

Your Name | [LinkedIn](https://linkedin.com/in/yourprofile) | [GitHub](https://github.com/yourusername)
