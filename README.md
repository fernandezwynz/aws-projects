# AWS Portfolio Projects

Six AWS portfolio projects based on the architectures in the guide, implemented
independently in Terraform and AWS CloudFormation where applicable.

| # | Project | Level | Main services |
|---|---|---|---|
| 1 | [Static Website Hosting](01-static-website-hosting/README.md) | Beginner | S3, CloudFront, WAF, optional ACM and Route 53 |
| 2 | [Three-Tier Web Application](02-three-tier-web-application/README.md) | Intermediate | VPC, ALB, EC2 Auto Scaling, RDS |
| 3 | [Serverless Application](03-serverless-application/README.md) | Intermediate | API Gateway, Lambda, DynamoDB, Cognito, WAF |
| 4 | [Event-Driven Application](04-event-driven-application/README.md) | Intermediate | API Gateway, Lambda, SNS, SQS, DynamoDB |
| 5 | [Containerized Microservices](05-containerized-microservices/README.md) | Advanced | ECS Fargate, ECR, Cloud Map, ALB |
| 6 | [GitHub Actions to ECS](06-github-actions-to-ecs/README.md) | Intermediate | GitHub Actions, OIDC, ECR, ECS Fargate, ALB |

Projects 1–5 contain `terraform/` and `cloudformation/` deployment options.
Project 6 uses Terraform for infrastructure and GitHub Actions for continuous
delivery. Use one IaC tool at a time; deploying both creates duplicate resources
and costs.

## Suggested learning path

1. Read the project's README and review the template before deploying.
2. Deploy one project at a time in a dedicated AWS sandbox account.
3. Test the outputs, inspect the resources, and add your own application code.
4. Destroy the stack when finished, then record architecture decisions and lessons.

## Safety and cost

- Review current AWS pricing before deploying. NAT gateways, RDS, load balancers,
  CloudFront, WAF, and running ECS tasks can incur charges.
- The three-tier project includes a NAT gateway and Multi-AZ RDS by default.
- Project 1's CloudFront WAF requires a `us-east-1` deployment. Its optional
  custom domain requires an ACM certificate in `us-east-1` and a Route 53 hosted
  zone you control.
- Never commit AWS credentials, state files, passwords, or other secrets. Use
  short-lived credentials/roles and a secured remote Terraform state backend.
- Inspect the Terraform plan or CloudFormation change set before applying.

These are learning templates, not production-ready systems. Add application
logic, monitoring, alerting, CI/CD, backups, and environment-specific controls
before using them for real workloads.
