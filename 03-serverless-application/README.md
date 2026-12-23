# 3. Serverless Application

**Level:** Intermediate  
**Architecture:** authenticated API Gateway REST API -> Lambda -> DynamoDB,
with Cognito user-pool authorization and a rate-limiting WAF.

The API provides `GET /items` and `POST /items`. Requests require a Cognito
user-pool token. Create a test user in the deployed user pool and obtain an ID
token before calling the API.

## Reference architecture diagram

This diagram follows the supplied guide. The included IaC implements the same
service flow with `GET` and `POST /items` and Cognito user-pool authorization.

```mermaid
flowchart LR
    mobile[Mobile app] -->|API request| waf[AWS WAF]
    waf -->|security rules applied| api[Amazon API Gateway]
    cognito[Amazon Cognito<br/>user pool] -. authenticates user .-> api
    api -->|authorized request| lambda[AWS Lambda]
    lambda -->|store or read data| dynamodb[(Amazon DynamoDB)]
```

## Deploy

Choose either `terraform/` or `cloudformation/`.

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Deploy `cloudformation\template.yaml` for the CloudFormation version. Use the
API URL output and Cognito pool/client outputs to exercise the API.

## Cost and security notes

The DynamoDB table uses on-demand capacity; API Gateway, Lambda, WAF, and
Cognito pricing depends on usage. The WAF is rate-based, not a complete
application security policy. Add validation, authorization tests, logging,
alarms, and data-retention controls before production use.

## Files

- `terraform/`: REST API, Lambda, DynamoDB, Cognito, WAF.
- `cloudformation/`: equivalent CloudFormation stack.
