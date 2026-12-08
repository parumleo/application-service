resource "aws_cloudwatch_metric_alarm" "target_availability" {
  alarm_name_prefix   = "orders-target-unhealthy-"
  alarm_description   = "Application target availability"
  namespace           = "AWS/ApplicationELB"
  metric_name         = "UnHealthyHostCount"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 2
  threshold           = 0
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.application.arn_suffix
    TargetGroup  = aws_lb_target_group.application.arn_suffix
  }

  tags = { Name = "orders-target-monitoring" }
}
