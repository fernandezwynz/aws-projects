# 2. Three-Tier Web Application

**Level:** Intermediate  
**Architecture:** internet-facing Application Load Balancer -> EC2 Auto Scaling
group in private subnets -> encrypted, Multi-AZ RDS MySQL database.

The EC2 instances serve a small demo page to make the load balancer testable.
Extend the launch template with your own application and database integration.
The RDS database is private; only the application security group can connect.

## Architecture diagram

```mermaid
flowchart LR
    user[Internet users] --> igw[Internet Gateway]
    igw --> alb[Application Load Balancer<br/>public subnets]

    subgraph vpc[VPC across two Availability Zones]
        subgraph public[Public subnets]
            alb
            nat[NAT Gateway]
        end
        subgraph app[Private application subnets]
            asg[EC2 Auto Scaling group<br/>demo web application]
        end
        subgraph data[Private database subnets]
            rds[(Amazon RDS for MySQL<br/>encrypted, Multi-AZ)]
        end
        alb -->|HTTP| asg
        asg -->|MySQL 3306| rds
        asg -->|outbound internet traffic| nat
    end
    nat --> igw
```

## Deploy

Choose one IaC implementation. Configure the AWS credentials and region first.
The Terraform example uses a password variable; provide it through a secure
secret source or `TF_VAR_db_password`, not a committed `.tfvars` file.

```powershell
cd terraform
terraform init
terraform plan -var="db_password=<strong-password>"
terraform apply -var="db_password=<strong-password>"
```

For CloudFormation, first save the database password as an SSM SecureString, then
deploy `cloudformation\template.yaml` with its parameter name. For example:

```powershell
aws ssm put-parameter --name /three-tier/db-password --type SecureString --value "<strong-password>"
```

Pass `/three-tier/db-password` as `DBPasswordParameterName` when deploying.
CloudFormation resolves the password through a secure dynamic reference.

## Cost and security notes

The NAT gateway, Application Load Balancer, EC2 instances, and Multi-AZ RDS
instance incur charges while running. Delete the stack when finished. Do not
store database passwords in source control or expose the database publicly.

## Files

- `terraform/`: VPC, public/private subnets, NAT, ALB, EC2 Auto Scaling, RDS.
- `cloudformation/`: equivalent CloudFormation stack.
