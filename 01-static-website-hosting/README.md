# 1. Static Website Hosting

**Level:** Beginner  
**Architecture:** private S3 origin -> CloudFront with Origin Access Control -> optional custom domain; CloudFront WAF protects the distribution.

## Reference architecture diagram

This diagram follows the supplied guide. The included IaC provisions a private
S3 origin behind CloudFront; it does not provision the backend API shown here.

```mermaid
flowchart LR
    users[Users] -->|DNS lookup| route53[Amazon Route 53]
    users -->|HTTPS website request| cloudfront[Amazon CloudFront]
    route53 -->|DNS alias| cloudfront
    waf[AWS WAF] -. applies security rules .-> cloudfront
    acm[AWS Certificate Manager] -. provides TLS certificate .-> cloudfront
    cloudfront -->|OAC-signed origin request| s3[(Amazon S3<br/>static website)]
    oac[Origin Access Control] -. secures origin access .-> cloudfront
    s3 -->|API call| backend[Backend API]
```

## Deploy

Choose either `terraform/` or `cloudformation/`; do not deploy both.

### Terraform

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Upload your site after deployment:

```powershell
aws s3 sync ..\site s3://<bucket-name> --delete
```

### CloudFormation

Deploy `cloudformation\template.yaml` in `us-east-1` (CloudFront-scoped WAF
resources are global but must be managed from that region). Upload site files to
the bucket name in the stack outputs with `aws s3 sync`.

## Custom domain (optional)

Set the domain, hosted-zone ID, and an ACM certificate ARN for a certificate
issued in `us-east-1`. The certificate must cover the domain and be validated
before the distribution is created. Without these values, use the CloudFront
domain output.

## Cleanup

Empty the S3 bucket before destroying the stack. Terraform also needs the bucket
emptied before `terraform destroy`. CloudFormation stack deletion likewise fails
while the bucket contains objects.

## Files

- `site/`: small sample page to replace with your portfolio.
- `terraform/`: S3, OAC, CloudFront, WAF, and optional DNS alias.
- `cloudformation/`: equivalent CloudFormation stack.
