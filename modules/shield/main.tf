resource "aws_shield_protection" "this" {
  for_each     = var.arns_to_protect
  name         = "${var.app_name}-${each.key}"
  resource_arn = each.value

  tags = {
    Name = "${var.app_name}-${each.key}"
  }
}


resource "aws_cloudwatch_metric_alarm" "this" {
  for_each            = var.arns_to_protect
  alarm_name          = "mesh_shield_ddos_${var.account_name}_${var.app_name}_${each.key}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "20"
  metric_name         = "DDoSDetected"
  namespace           = "AWS/DDoSProtection"
  period              = "60"
  statistic           = "Maximum"
  threshold           = "0"
  treat_missing_data  = "notBreaching"
  alarm_description   = "Whenever DDoSDetected is - Greater than 0"

  dimensions = {
    ResourceArn = each.value
  }
}

resource "aws_cloudwatch_event_rule" "this" {
  name = "mesh_shield_ddos_rule_${var.account_name}_${var.app_name}_eu_west_2"


  event_pattern = jsonencode(
    {
      source      = ["aws.cloudwatch"]
      detail-type = ["CloudWatch Alarm State Change"]
      resources = [
        for alarm in aws_cloudwatch_metric_alarm.this : alarm.arn
      ]
  })

  event_bus_name = "default"

}

resource "aws_cloudwatch_event_target" "this" {
  rule      = aws_cloudwatch_event_rule.this.name
  target_id = "SendToCSOC"
  arn       = "arn:aws:events:eu-west-2:${var.csoc_account_id}:event-bus/shield-eventbus"
  role_arn  = var.event_bridge_to_csoc_role_arn
}
