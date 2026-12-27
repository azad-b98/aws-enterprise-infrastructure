output "vpc_id" {
  description = "The ID of the created VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "The CIDR block of the created VPC."
  value       = aws_vpc.main.cidr_block
}

output "subnet_ids" {
  description = "IDs of all deployed subnets"

  value = {
    for name, subnet in aws_subnet.main :
    name => subnet.id
  }
}

output "lb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = aws_lb.web.dns_name
}

output "lb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = aws_lb.web.arn
}

output "target_group_arn" {
  description = "ARN of the web target group"
  value       = aws_lb_target_group.web.arn
}

output "sns_topic_arn" {
  description = "SNS infrastructure alert topic"
  value       = aws_sns_topic.alerts.arn
}

output "alb_health_alarm" {
  description = "Cloudwatch ALB health alarm"
  value       = aws_cloudwatch_metric_alarm.unhealthy_targets.alarm_name
}

output "asg_cpu_alarm" {
  description = "ASG CPU utilization alarm"
  value       = aws_cloudwatch_metric_alarm.asg_cpu_high.alarm_name
}

output "cloudwatch_dashboard" {
  description = "Cloudwatch infrastructure dashboard"
  value       = aws_cloudwatch_dashboard.infrastructure.dashboard_name
}