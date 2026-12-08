output "alb_dns_name" {
  value = aws_lb.application.dns_name
}

output "alb_arn" {
  value = aws_lb.application.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.application.arn
}

output "instance_ids" {
  value = { for name, node in aws_instance.application : name => node.id }
}

output "instance_security_group_id" {
  value = aws_security_group.application.id
}

output "alb_security_group_id" {
  value = aws_security_group.load_balancer.id
}
