# 6. GitHub Actions to Amazon ECS

**Level:** Intermediate
**Architecture:** GitHub Actions -> GitHub OIDC -> Amazon ECR -> ECS Fargate
service behind an Application Load Balancer.

On each push to `main` that changes this project, GitHub Actions builds the
container, tags it with the commit SHA, pushes it to ECR, registers an updated
ECS task definition, and waits for the service deployment to stabilize. AWS
credentials are short-lived OIDC role sessions; no AWS access keys are stored in
GitHub.

The sample NGINX site is intentionally small so the build and rollout are easy
to follow. The Terraform-created service initially uses the public
`nginx:alpine` image; the first successful workflow run replaces it with the
project's own image.

## Architecture

```mermaid
flowchart LR
    dev[Push to main] --> gha[GitHub Actions]
    gha -->|OIDC assume role| iam[AWS IAM deployment role]
    gha -->|build and push| ecr[Amazon ECR]
    gha -->|register task definition and update service| ecs[ECS Fargate service]
    users[Users] --> alb[Application Load Balancer]
    alb -->|HTTP port 80| ecs
    ecs -->|pull image| ecr
    ecs --> logs[CloudWatch Logs]
```

## Prerequisites

- An AWS account and AWS CLI credentials with permission to deploy the
  infrastructure. Terraform uses your local AWS credentials only during setup.
- Terraform 1.5 or later and Docker.
- A GitHub repository where Actions is enabled, with this project committed.

## Deploy the infrastructure

From the project directory:

```powershell
cd terraform
terraform init
terraform plan
terraform apply
```

The defaults target `us-west-2`, repository `fernandezwynz/aws-projects`, and
branch `main`. Adjust `variables.tf` or pass `-var` options to match your
repository and deployment branch. The GitHub OIDC trust policy is limited to
that repository and branch.

After applying, note the Terraform outputs. In GitHub, open **Settings >
Secrets and variables > Actions > Variables** and add these repository
variables:

| Variable | Value |
|---|---|
| `AWS_ROLE_ARN` | Terraform output `github_actions_role_arn` |
| `AWS_REGION` | Terraform output `aws_region` |
| `ECR_REPOSITORY` | Terraform output `ecr_repository_name` |
| `ECS_CLUSTER` | Terraform output `ecs_cluster_name` |
| `ECS_SERVICE` | Terraform output `ecs_service_name` |
| `ECS_TASK_FAMILY` | Terraform output `ecs_task_family` |

These are resource identifiers, not credentials. The workflow has no static
AWS keys or other required GitHub secrets.

Push a change under `06-github-actions-to-ecs/` to `main`, or run the workflow
manually from the **Actions** tab with `main` selected. Open the `load_balancer_url` Terraform
output to view the running site. The initial workflow may take several minutes
while ECS replaces the starter NGINX image.

The GitHub OIDC identity provider is account-wide. If it already exists in the
AWS account, import it into this Terraform state before applying rather than
trying to create a duplicate:

```powershell
terraform import aws_iam_openid_connect_provider.github arn:aws:iam::<account-id>:oidc-provider/token.actions.githubusercontent.com
```

## Workflow behavior

The workflow file is
`.github/workflows/deploy.yml`. It:

1. Requests a GitHub OIDC token and assumes the Terraform-created IAM role.
2. Builds the Docker image and pushes a commit-SHA tag to the ECR repository.
3. Reads the current task definition, changes only the application image, and
   registers a new revision.
4. Updates the ECS service and waits until it is stable.

The ECR repository uses immutable tags, and the task execution role is separate
from the GitHub deployment role. The deployment role is limited to this
repository's ECR repository, ECS service, task roles, and task-definition
operations. After initial infrastructure creation, GitHub Actions owns the
ECS service's active task-definition revision. Terraform ignores changes to
that service field so a later `terraform apply` does not roll the application
back to the starter image. Terraform continues to manage the service's other
configuration, including its desired task count.

## Cost and security notes

The Application Load Balancer, public IPv4 addresses assigned to running tasks,
Fargate tasks, and CloudWatch Logs can incur charges. This demo uses one task
and public subnets to avoid a NAT gateway fee. Delete the deployment when not in
use.

The ALB listener is HTTP-only and internet-facing for easy demonstration; do
not use it for sensitive traffic. Add HTTPS, a domain, and suitable application
controls before real use. The GitHub role trusts only the configured repository
and branch, but anyone able to push to that branch can trigger a deployment.
Protect the branch and review workflow changes.

`terraform destroy` removes the infrastructure and ECR images, but Terraform
state may retain resource metadata. Keep the state file private and never
commit it.

## Files

- `terraform/`: VPC, ALB, ECR, ECS Fargate, task roles, and GitHub OIDC role.
- `.github/workflows/deploy.yml`: build, push, and ECS rollout workflow.
- `app/` and `Dockerfile`: sample NGINX site and container build.
