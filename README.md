# Order Aggregation Service – Infrastructure

This repository manages an HTTP order aggregation service deployed on two EC2 instances behind an AWS Application Load Balancer. The application uses a shared Terraform configuration for networking, compute resources, request routing, and availability monitoring.

## Repository contents

- `compute.tf` — EC2, instance profile and application instance configuration
- `network.tf` — VPC subnet selection and security groups
- `load-balancer.tf` — load balancer, listener and target groups
- `monitoring.tf` — CloudWatch target availability alarm
- `user-data/bootstrap.sh.tftpl` — service installation and configuration
- `scripts/inspect_requests.sh` — HTTP response sampling
- `outputs.tf` — resource identifiers and application endpoint

## Prerequisites

- Terraform 1.5 or later and a compatible AWS provider
- AWS region with a default VPC and subnets across at least two Availability Zones
- Sufficient AWS permissions for EC2, IAM, ELBv2, CloudWatch and SSM
- An HCP Terraform workspace connected to the Git repository and configured to authenticate to AWS

## Deployment

The repository is intended to be applied through an HCP Terraform VCS-connected workspace. Configure the workspace's connected branch and working directory, then review and confirm the Terraform plan in the workspace Runs page.

The workspace's AWS authentication is configured outside this repository. Do not add credentials or workspace secrets to source files. Auto-apply should be disabled for manually reviewed deployments.

The environment creates billable AWS resources. Verify the account, region and planned resources before approving a deployment.

## Application interface

- `GET /health` — HTTP process status
- `GET /ready` — application readiness
- `GET /api/summary` — aggregated order count

The application listens on port 8080 on the EC2 instances and is reachable through the ALB on port 80.

After deployment, read `alb_dns_name` from HCP Terraform Outputs. To sample the API, run:

```bash
bash scripts/inspect_requests.sh YOUR_ALB_DNS 30 results/requests.csv
```

The EC2 instances use Systems Manager for administration. Review target registration and health in the AWS EC2 console under Target Groups.

## Security and operations

Application port 8080 permits ingress only from the ALB security group; there is no inbound SSH rule. Public ALB HTTP is intended only for a restricted staging environment. Production deployments should enforce TLS, dedicated private application subnets, and approved operational controls.

Treat Terraform state, IAM credentials, and HCP workspace access as sensitive. Perform clean-up only after reviewing the resources and the destroy plan in the intended workspace.
