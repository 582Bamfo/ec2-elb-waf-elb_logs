data "aws_elb_service_account" "main" {}

#s3 bucket for loadbalacer access logs
resource "aws_s3_bucket" "lb_logs" {
  bucket = "${var.env}-lb-logs"
  
  tags = {
    Environment = var.env
    Name        = "${var.env}-lb-logs"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "lb_logs" {
  bucket = aws_s3_bucket.lb_logs.id

  rule {
    id     = "expire_logs"
    status = "Enabled"

    expiration {
      days = 365
    }
  }
}

data "aws_iam_policy_document" "lb_logs" {
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [data.aws_elb_service_account.main.arn]
    }
    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.lb_logs.arn}/*"]
  }
  
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = [data.aws_elb_service_account.main.arn]
    }
    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.lb_logs.arn]
  }
}

resource "aws_s3_bucket_policy" "lb_logs" {
  bucket = aws_s3_bucket.lb_logs.id
  policy = data.aws_iam_policy_document.lb_logs.json

}

variable "env" {
  default = "dev"
}