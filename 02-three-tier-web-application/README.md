# 2. Three-Tier Web Application

**Level:** Intermediate  
**Architecture:** internet-facing Application Load Balancer -> EC2 Auto Scaling
group in private subnets -> encrypted, Multi-AZ RDS MySQL database.

The EC2 instances serve a small demo page to make the load balancer testable.
Extend the launch template with your own application and database integration.
The RDS database is private; only the application security group can connect.

## Reference architecture diagram

This diagram follows the supplied guide. The included IaC is a simpler variant
with one public load balancer, one EC2 application tier, and RDS.

```mermaid
flowchart LR
    users[Internet users] --> publicAlb[Internet-facing Application Load Balancer]

    subgraph vpc[VPC]
        internalAlb[Internal Application Load Balancer]
        asg[EC2 Auto Scaling group]
        subgraph az1[Availability Zone 1]
            web1[Presentation tier<br/>EC2 web server]
            app1[Application tier<br/>EC2 backend]
            primary[(Amazon RDS<br/>primary database)]
        end
        subgraph az2[Availability Zone 2]
            web2[Presentation tier<br/>EC2 web server]
            app2[Application tier<br/>EC2 backend]
            standby[(Amazon RDS<br/>failover database)]
        end
        publicAlb --> web1
        publicAlb --> web2
        web1 --> internalAlb
        web2 --> internalAlb
        internalAlb --> app1
        internalAlb --> app2
        app1 -->|database traffic| primary
        app2 -->|database traffic| primary
        primary -. synchronous replication .-> standby
        asg -. scales presentation tier .-> web1
        asg -. scales presentation tier .-> web2
    end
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
