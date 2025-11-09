#data source default vpc
data "aws_vpc" "default" {
  default = true
}

#data source default subnet
data "aws_subnets" "default" {
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# Create a new load balance
resource "aws_lb" "simplydan-elb" {
name = "simplydan-elb"
internal = false
load_balancer_type = "application"
security_groups = [aws_security_group.elb.id]
subnets = data.aws_subnets.default.ids
access_logs {
  enabled = true
  bucket = aws_s3_bucket.lb_logs.bucket
  prefix = "simplydan-elb"
}
  
}

#creating of load balancer security group
resource "aws_security_group" "elb" {
  name = "simplydan-web-elb"
  
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}


# target group for the load balancer
resource "aws_lb_target_group" "simplydan-tg" {
  name     = "simplydan-lb-tg"
  port     = 80
  protocol = "HTTP"
  target_type = "instance"
  ip_address_type = "ipv4"
  health_check {
    enabled = true
    interval = 30
    path = "/"
    healthy_threshold = 3
  }
  vpc_id   = data.aws_vpc.default.id
}


# Create a new load balancer listener for port 80 and redirect to port 443
resource "aws_lb_listener" "simplydan-listener" {
  load_balancer_arn = aws_lb.simplydan-elb.arn
  port              = "80"
  protocol          = "HTTP"
  
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.simplydan-tg.arn
  }
}

# Attach the instance to the target group
resource "aws_lb_target_group_attachment" "simplydan" {
  target_group_arn = aws_lb_target_group.simplydan-tg.arn
  target_id        = aws_instance.simplydan.id
  port             = 80
}
