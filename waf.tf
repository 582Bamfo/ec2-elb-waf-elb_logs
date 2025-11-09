resource "aws_wafv2_web_acl" "simplydan" {
  name        = "SimplyDanWaf-managed-rule"
  description = "SimplyDanWaf AWS-managed-rul."
  scope       = "REGIONAL"

  default_action {
    allow {}
  }
#AWSManagedRulesCommonRuleSet
  rule {
    name     = "SimplyDanWaf-managed-rule-1"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "simplydan-rule-metric-name"
      sampled_requests_enabled   = true
    }
  }

#AWSManagedRulesAmazonIpReputationList
  rule {
    name     = "SimplyDanWaf-managed-rule-2"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "simplydan-ip-reputation-metric"
      sampled_requests_enabled   = true
    }
  }

#AWSManagedRulesSQLiRuleSet
  rule {
    name     = "SimplyDanWaf-managed-rule-3"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "simplydantech-metric-name"
      sampled_requests_enabled   = true
    }
  }


  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "dantech-metric-name"
    sampled_requests_enabled   = true
  }
}


resource "aws_wafv2_web_acl_association" "multiple_lbs" {
  for_each = {
    simplydan = aws_lb.simplydan-elb.arn
    # another   = aws_lb.another-elb.arn
  }
  
  resource_arn = each.value
  web_acl_arn  = aws_wafv2_web_acl.simplydan.arn
}
