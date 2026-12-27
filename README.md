# AWS Enterprise Infrastructure with Terraform

![Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC) ![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900) ![Status](https://img.shields.io/badge/Status-Lab%20validated-green)

## Overview

A hands-on AWS cloud administration and infrastructure-as-code portfolio project. The environment provisions a multi-AZ network, internet-facing Application Load Balancer (ALB), Ubuntu/Nginx web servers managed by an Auto Scaling Group (ASG), IAM roles, and CloudWatch monitoring with SNS email alerts. Terraform is used to create, update, and destroy the lab reproducibly.

> **Scope:** This is a learning environment, not a production-ready application. HTTP is used for the demonstration. HTTPS, private application compute, and additional hardening remain future improvements.

## Architecture

```mermaid
flowchart TB
    U[Internet users] --> ALB[Internet-facing Application Load Balancer
HTTP listener :80]
    ALB --> TG[Target group
HTTP health check /]
    subgraph AWS["AWS ap-southeast-1 | VPC 10.20.0.0/16"]
      subgraph AZA["Availability Zone 1a"]
        PA[Public subnet A
10.20.1.0/24]
        PRA[Private subnet A
10.20.11.0/24]
        ECA[ASG Ubuntu EC2 + Nginx]
        PA --- ECA
      end
      subgraph AZB["Availability Zone 1b"]
        PB[Public subnet B
10.20.2.0/24]
        PRB[Private subnet B
10.20.12.0/24]
        ECB[ASG Ubuntu EC2 + Nginx]
        PB --- ECB
      end
      ASG[Auto Scaling Group
min 2 / desired 2 / max 4] -. launches .-> ECA
      ASG -. launches .-> ECB
      IGW[Internet Gateway] --- PUBRT[Public route table
0.0.0.0/0 to IGW]
      PUBRT --- PA
      PUBRT --- PB
      PRIVRT[Private route table
local route only] --- PRA
      PRIVRT --- PRB
    end
    TG --> ECA
    TG --> ECB
    CW[CloudWatch metrics, alarms and dashboard] -. monitors .-> ALB
    CW -. monitors .-> ASG
    CW --> SNS[SNS topic and confirmed email alerts]
```

**Architecture notes:** ALB is placed in both public subnets. The ASG currently launches web instances in public subnets with public IPv4 addresses for bootstrap and Systems Manager access. The web Security Group permits HTTP from the ALB Security Group, rather than from the entire internet. Private subnets are provisioned but do not yet host the web servers or a database. The diagram shows the intended steady state of two instances; scaling may temporarily change the count.

## Components

| Area | AWS service / configuration |
|---|---|
| Networking | VPC `10.20.0.0/16`; two public and two private `/24` subnets across two AZs; Internet Gateway; route tables |
| Security | Separate ALB, web and application Security Groups; IAM instance profile; IMDSv2 |
| Compute | Ubuntu 24.04, Nginx bootstrap via EC2 user data, EC2 Launch Template |
| Availability | ALB target group and health checks; ASG min 2, desired 2, max 4; CPU target tracking at 60% |
| Observability | CloudWatch dashboard: CPU, ALB requests, unhealthy targets, ASG capacity |
| Alerts | CloudWatch alarms for unhealthy ALB targets and high ASG CPU; SNS email subscription |
| Provisioning | Terraform AWS provider and CLI; AWS CLI for verification |

## Demonstrated outcomes

- Created and validated VPC, subnet, routing and Security Group configuration.
- Installed Nginx through Terraform EC2 `user_data` and verified an HTTP 200 response.
- Verified healthy ALB targets across Availability Zones and tested manual failover/recovery.
- Migrated individually managed instances to an ASG and observed successful rolling instance refresh.
- Tested ASG automatic instance replacement: replacement registered healthy while the old target drained.
- Confirmed SNS email delivery, CloudWatch alarm notification and all four dashboard widgets.

## Repository layout

The original lab uses root-module Terraform files. Some filenames may vary (`output.tf` vs `outputs.tf`). A later refactor will introduce modules.

```text
aws-enterprise-infra/
├── providers.tf
├── variables.tf
├── terraform.tfvars            # local values; do not commit personal values
├── main.tf                     # VPC and subnets
├── network-routing.tf          # gateway, route tables and associations
├── security-groups.tf
├── iam.tf
├── alb.tf
├── autoscaling.tf
├── monitoring.tf
├── dashboard.tf
├── nginx-setup.sh
├── output.tf                   # or outputs.tf
├── .gitignore
└── README.md
```

## Prerequisites

- AWS account with appropriate IAM permissions and a budget alert.
- Terraform CLI, AWS CLI, VS Code and PowerShell (Windows examples below).
- Configured AWS credentials through a supported AWS CLI profile or identity mechanism. Never commit credentials.
- Review AWS pricing in the selected region (`ap-southeast-1`) before deployment.

## Deploy

From the project root in **Windows PowerShell**:

```powershell
aws sts get-caller-identity
terraform init
terraform fmt -check
terraform validate
terraform plan -out=deployment.tfplan
terraform show deployment.tfplan
terraform apply deployment.tfplan
```

Confirm the plan before applying. If an SNS email subscription is provisioned, confirm the subscription through the AWS email message. Resource IDs, public IPs and ALB DNS names are dynamically assigned and can change after rebuilds.

## Validate

```powershell
terraform output
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names dev-web-asg --region ap-southeast-1
aws elbv2 describe-target-health --target-group-arn (terraform output -raw target_group_arn) --region ap-southeast-1
$alb = terraform output -raw lb_dns_name
curl.exe -I "http://$alb"
```

Expected: ASG instances `InService` and `Healthy`, two healthy targets in steady state, and HTTP `200 OK` through the ALB. Check CloudWatch > Dashboards for `dev-infrastructure-dashboard` and confirm SNS alerts separately.

## Cost and cleanup

This is a **pay-as-you-go** AWS lab. EC2, EBS, public IPv4 addresses, ALB capacity, CloudWatch and SNS may incur charges. Costs depend on region, runtime, traffic and account benefits; no fixed total is guaranteed. Avoid leaving the environment running unattended.

```powershell
terraform plan -destroy
terraform destroy
terraform state list
```

Review the destroy plan first. Destruction removes Terraform-managed infrastructure, including ASG instances and their ephemeral root volumes; preserve any important data separately. Verify the AWS console for orphaned chargeable resources after cleanup. Keep `.tf` files and `.terraform.lock.hcl` for reproducible redeployment.

## Security and operational limitations

- Current demonstration is **HTTP only**. Add ACM-managed TLS and an HTTPS listener for real-world use.
- Current ASG instances have public IPv4 addresses for lab bootstrap. A production design should consider private subnets with NAT or VPC endpoints, least-privilege egress and private administration.
- CloudWatch alarms are not substitutes for application-level monitoring and incident response.
- Terraform state can contain sensitive metadata. Do not commit state, secrets, credentials or local variable files with private values.
- This project demonstrates infrastructure administration concepts; it is not presented as a certified or production-hardened reference architecture.

## Phase 10: In progress

- Refactor the root configuration into reusable `network`, `security`, `compute`, `load-balancing` and `monitoring` modules.
- Configure a remote S3 Terraform backend with appropriate encryption, access control and state locking; migrate existing state carefully.
- Add CI checks (`terraform fmt -check`, `terraform validate`, reviewed plans) and repository documentation.

## Future enhancements

- HTTPS with AWS Certificate Manager and DNS.
- Private-tier compute and a managed database with appropriate network controls.
- More comprehensive CloudWatch logs, backup/recovery exercises, cost alarms and security hardening.

## Visual evidence

<img width="1334" height="606" alt="Screenshot 2026-12-27 165313" src="https://github.com/user-attachments/assets/0877c740-7dc0-4d28-a0e1-b62adb86a201" />

<img width="1347" height="618" alt="Screenshot 2026-12-27 170504" src="https://github.com/user-attachments/assets/1daaaaf6-e437-4003-a7e3-f0e991c23b02" />

