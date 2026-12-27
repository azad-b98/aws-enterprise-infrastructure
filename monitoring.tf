resource "aws_cloudwatch_metric_alarm" "unhealthy_targets" {
  alarm_name        = "${var.environment}-alb-unhealthy-targets"
  alarm_description = "Alert when ALB targets become unhealthy"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  statistic   = "Maximum"

  period             = 60
  evaluation_periods = 2

  threshold           = 0
  comparison_operator = "GreaterThanThreshold"

  treat_missing_data = "notBreaching"

  dimensions = {
    LoadBalancer = aws_lb.web.arn_suffix
    TargetGroup  = aws_lb_target_group.web.arn_suffix
  }

  alarm_actions = [
    aws_sns_topic.alerts.arn
  ]

  tags = {
    Name = "${var.environment}-alb-health-alarm"
  }
}

resource "aws_cloudwatch_metric_alarm" "asg_cpu_high" {
  alarm_name        = "${var.environment}-asg-high-cpu"
  alarm_description = "Alert when ASG average CPU exceeds 70 percent"

  namespace   = "AWS/EC2"
  metric_name = "CPUUtilization"
  statistic   = "Average"

  period             = 300
  evaluation_periods = 2

  threshold           = 70
  comparison_operator = "GreaterThanThreshold"

  treat_missing_data = "notBreaching"

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web.name
  }

  alarm_actions = [
    aws_sns_topic.alerts.arn
  ]

  tags = {
    Name = "${var.environment}-asg-cpu-alarm"
  }
}

resource "aws_sns_topic" "alerts" {
  name = "${var.environment}-infrastructure-alerts"

  tags = {
    Name = "${var.environment}-infrastructure-alerts"
  }
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}