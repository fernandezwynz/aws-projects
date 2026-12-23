# 4. Event-Driven Application

**Level:** Intermediate  
**Architecture:** API Gateway -> publisher Lambda -> SNS topic -> SQS work
queue -> consumer Lambda, with a redrive dead-letter queue and DynamoDB
idempotency records.

`POST /events` publishes a JSON event. SNS fans out to the SQS subscriber; the
consumer records each event ID once, making repeated deliveries safe for this
demo. Failed messages are moved to the DLQ after repeated receives.

## Reference architecture diagram

This diagram follows the supplied guide. The included IaC instead publishes
through SNS before SQS and adds DynamoDB idempotency records; see the template.

```mermaid
flowchart LR
    mobile[Mobile app] --> api[Amazon API Gateway]
    api -->|create order| createOrder[Create-order Lambda]
    createOrder -->|enqueue order| queue[Amazon SQS order queue]
    queue -->|process order| fulfillOrder[Fulfill-order Lambda]
    fulfillOrder -->|publish notification| sns[Amazon SNS topic]
    queue -->|after repeated failures| dlq[(Amazon SQS dead-letter queue)]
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
API URL output to submit a JSON body such as `{"eventId":"demo-1","type":"order.created"}`.

## Cost and security notes

API Gateway, Lambda, SNS, SQS, and DynamoDB may incur usage-based charges. This
demo endpoint is unauthenticated; add authentication and request validation
before exposing it publicly. Configure retention, alarms, and a DLQ inspection
or replay process for real workloads.

## Files

- `terraform/`: API Gateway, publisher/consumer Lambdas, SNS, SQS/DLQ, DynamoDB.
- `cloudformation/`: equivalent CloudFormation stack.
