# 4. Event-Driven Application

**Level:** Intermediate  
**Architecture:** API Gateway -> publisher Lambda -> SNS topic -> SQS work
queue -> consumer Lambda, with a redrive dead-letter queue and DynamoDB
idempotency records.

`POST /events` publishes a JSON event. SNS fans out to the SQS subscriber; the
consumer records each event ID once, making repeated deliveries safe for this
demo. Failed messages are moved to the DLQ after repeated receives.

## Deploy

Choose either `terraform/` or `cloudformation/`.

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

Deploy `cloudformation\template.yaml` for the CloudFormation version. Use the
API URL output to submit a JSON body such as `{"eventId":"demo-1","type":"order.created"}`.

## Cost and security notes

API Gateway, Lambda, SNS, SQS, and DynamoDB may incur usage-based charges. This
demo endpoint is unauthenticated; add authentication and request validation
before exposing it publicly. Configure retention, alarms, and a DLQ inspection
or replay process for real workloads.

## Files

- `terraform/`: API Gateway, publisher/consumer Lambdas, SNS, SQS/DLQ, DynamoDB.
- `cloudformation/`: equivalent CloudFormation stack.
