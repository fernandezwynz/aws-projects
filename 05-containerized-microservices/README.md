# 5. Containerized Microservices

**Level:** Advanced  
**Architecture:** Application Load Balancer -> two ECS Fargate services in
private subnets, with ECR repositories, Cloud Map service discovery, and ECS
service auto scaling.

The template defaults to public NGINX images so the infrastructure can start
without a build/push step. Replace the image parameters with your versioned ECR
image URIs after publishing your own container images. `/product/*` and
`/cart/*` route to separate services.

## Architecture diagram

```mermaid
flowchart LR
    client[Client] --> igw[Internet Gateway]
    igw --> alb[Application Load Balancer<br/>public subnets]

    subgraph vpc[VPC across two Availability Zones]
        subgraph public[Public subnets]
            alb
            nat[NAT Gateway]
        end
        subgraph private[Private subnets]
            product[Product ECS Fargate service]
            cart[Cart ECS Fargate service]
            discovery[AWS Cloud Map<br/>private service discovery]
        end
        alb -->|default and /product/*| product
        alb -->|/cart/*| cart
        product -. service discovery .-> discovery
        cart -. service discovery .-> discovery
        product -->|outbound internet traffic| nat
        cart -->|outbound internet traffic| nat
    end
    nat --> igw
    ecr1[(Amazon ECR<br/>product repository)] -->|container image| product
    ecr2[(Amazon ECR<br/>cart repository)] -->|container image| cart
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
