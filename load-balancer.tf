resource "aws_lb" "application" {
  name_prefix        = "orders-"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.load_balancer.id]
  subnets            = local.application_subnets

  tags = { Name = "orders-api-alb" }
}

resource "aws_lb_target_group" "application" {
  name_prefix = "ord-"
  port        = var.service_port
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.selected.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/health"
    protocol            = "HTTP"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 15
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
  }

  tags = { Name = "orders-api-targets" }
}

resource "aws_lb_target_group_attachment" "application" {
  for_each         = aws_instance.application
  target_group_arn = aws_lb_target_group.application.arn
  target_id        = each.value.id
  port             = var.service_port
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.application.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.application.arn
  }
}
