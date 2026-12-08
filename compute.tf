data "aws_ssm_parameter" "linux_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_iam_role" "application" {
  name_prefix = "orders-app-role-"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy_attachment" "management" {
  role       = aws_iam_role.application.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "application" {
  name_prefix = "orders-app-profile-"
  role        = aws_iam_role.application.name
}

locals {
  application_nodes = {
    east = {
      subnet_id  = local.application_subnets[0]
      feed_file  = "/var/lib/order-aggregation/current/orders.json"
    }
    west = {
      subnet_id  = local.application_subnets[1]
      feed_file  = "/var/lib/order-aggregation/feeds/orders.json"
    }
  }
}

resource "aws_instance" "application" {
  for_each = local.application_nodes

  ami                         = data.aws_ssm_parameter.linux_ami.value
  instance_type               = var.instance_type
  subnet_id                   = each.value.subnet_id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.application.id]
  iam_instance_profile        = aws_iam_instance_profile.application.name
  user_data                   = templatefile("${path.module}/user-data/bootstrap.sh.tftpl", {
    node_name  = each.key
    feed_file  = each.value.feed_file
    port       = var.service_port
  })

  root_block_device {
    volume_type = "gp3"
    volume_size = 8
    encrypted   = true
  }

  tags = { Name = "orders-api-${each.key}" }
}
