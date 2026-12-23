# 5. Containerized Microservices

**Level:** Advanced  
**Architecture:** Application Load Balancer -> two ECS Fargate services in
private subnets, with ECR repositories, Cloud Map service discovery, and ECS
service auto scaling.

The template defaults to public NGINX images so the infrastructure can start
without a build/push step. Replace the image parameters with your versioned ECR
image URIs after publishing your own container images. `/product/*` and
`/cart/*` route to separate services.

## Reference architecture diagram

This diagram follows the supplied guide. The included IaC is a different,
simplified variant using an ALB and Fargate services without the S3 frontend
or databases shown below.

```mermaid
flowchart LR
    users[Users] -->|load website| s3[Amazon S3<br/>static website]
    s3 -->|browser API calls| alb[Application Load Balancer]

    subgraph vpc[VPC]
        autoscaling[Amazon EC2 Auto Scaling]
        subgraph cluster[Amazon ECS cluster]
            product[Product catalog service<br/>containers]
            cart[Shopping cart service<br/>containers]
        end
        productDb[(Amazon RDS<br/>product catalog database)]
        cartDb[(Amazon DynamoDB<br/>shopping cart database)]
        alb -->|/product| product
        alb -->|/cart| cart
        product --> productDb
        cart --> cartDb
        autoscaling -. scales cluster capacity .-> product
        autoscaling -. scales cluster capacity .-> cart
    end
```

## Deploy

Choose either `terraform/` or `cloudformation/`.

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

After deployment, authenticate Docker to the ECR repositories from the stack
outputs, build and push your services, then update each service image to the new
ECR URI. For CloudFormation, deploy `cloudformation\template.yaml` and follow
the same ECR workflow using its outputs.

## Cost and security notes

The NAT gateway, ALB, and running Fargate tasks incur charges. Scale services to
zero or delete the stack when not in use. ECR repositories retain images after
the stack is deleted unless configured otherwise. Add TLS, authentication,
application health checks, and least-privilege task roles before production use.

## Files

- `terraform/`: VPC, ALB, ECS Fargate, ECR, Cloud Map, service auto scaling.
- `cloudformation/`: equivalent CloudFormation stack.
