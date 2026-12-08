data "aws_vpc" "selected" {
  default = true
}

data "aws_subnets" "selected" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.selected.id]
  }
}

data "aws_subnet" "details" {
  for_each = toset(data.aws_subnets.selected.ids)
  id       = each.value
}

locals {
  subnet_per_az = {
    for subnet in data.aws_subnet.details : subnet.availability_zone => subnet.id
  }
  availability_zones = sort(keys(local.subnet_per_az))
  application_subnets = [
    for az in slice(local.availability_zones, 0, 2) : local.subnet_per_az[az]
  ]
}

resource "aws_security_group" "load_balancer" {
  name_prefix = "orders-alb-"
  description = "Application load balancer ingress and egress"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    description = "HTTP client connections"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Application service traffic"
    from_port   = var.service_port
    to_port     = var.service_port
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.selected.cidr_block]
  }

  tags = { Name = "orders-alb-security" }
}

resource "aws_security_group" "application" {
  name_prefix = "orders-app-"
  description = "Application traffic from load balancer"
  vpc_id      = data.aws_vpc.selected.id

  ingress {
    description     = "Application HTTP from ALB"
    from_port       = var.service_port
    to_port         = var.service_port
    protocol        = "tcp"
    security_groups = [aws_security_group.load_balancer.id]
  }

  egress {
    description = "AWS Systems Manager and package access"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "orders-app-security" }
}
