data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  
  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

resource "aws_security_group" "web" {
  name = "simplydan-web"
  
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

resource "aws_launch_template" "simplydan" {
  name = "simplydan"

  image_id = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  user_data = filebase64("${path.module}/simplydan.sh")

 tags = {
      Name = "simplydan"
    }
  
}

data "aws_subnets" "public" {
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

resource "aws_instance" "simplydan" {
  subnet_id                   = data.aws_subnets.public.ids[0]
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.web.id]
  
  launch_template{
    id = aws_launch_template.simplydan.id
   version = "$Latest"
  }
}