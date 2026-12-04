#S3 Backend
# module "backend" {
#   source = "./networking-module/"
# }
terraform {
  backend "s3" {
    bucket       = "terraform-state-file-s3-1987"
    key          = "terraform.tfstate"
    region       = "us-east-2"
    encrypt      = true
    use_lockfile = true 
  }
}

#Instances
resource "aws_instance" "server1" {
  ami                    = "ami-0fcb94efd00764cf7"
  instance_type          = "t3.micro"
  associate_public_ip_address = true
  subnet_id              = module.myvpc.pub1-id
  vpc_security_group_ids = [aws_security_group.server1.id]
  user_data = <<-EOF
  #!/bin/bash
  sudo apt update
  sudo apt install apache2 -y
  sudo systemctl start apache2
  EOF

  tags = {
    Name = "Tomcat"
  }
}

resource "aws_instance" "server2" {
  ami           = "ami-0fcb94efd00764cf7"
  instance_type = "t3.micro"
  subnet_id     =  module.myvpc.priv-id
  tags = {
    Name = "Jenkins"
  }
}



 

# VPC
module "myvpc" {
  source = "./networking-module"
  vpc-cidr = "192.168.0.0/16"
  sub-pub1 = "192.168.1.0/24"
  sub-pub2 = "192.168.2.0/24"
  sub-priv1 = "192.168.3.0/24"
  

}



# Creating Security Group for server1

resource "aws_security_group" "server1" {
  name        = "sg"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      =  module.myvpc.vpc-id


  ingress {
  description = "HTTP from anywhere"
  from_port   = 80
  to_port     = 80
  protocol    = "tcp"
  cidr_blocks  = ["0.0.0.0/0"]
}

  ingress {
  description = "SSH from anywhere"
  from_port   = 22
  to_port     = 22
  protocol    = "tcp"
  cidr_blocks  = ["0.0.0.0/0"]
}



egress {
  from_port  = 0
  to_port    = 0
  protocol   = "-1"
  cidr_blocks = ["0.0.0.0/0"]
}
  tags = {
    Name = "Tomcat-sg"
  }
}


# Load balancer and components
resource "aws_lb" "test" {
  name                = "test-lb-tf"
  internal            = false
  load_balancer_type  = "application"
  security_groups     = [aws_security_group.server1.id]
  subnets             = [module.myvpc.pub1-id,module.myvpc.pub2-id]
  tags = {
    Name = "App-load-balancer"

  }
  
}

# Target Group
resource "aws_lb_target_group" "test" {
  name     = "tf-example-lb-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = module.myvpc.vpc-id
}

resource "aws_lb_target_group_attachment" "test" {
  target_group_arn  = aws_lb_target_group.test.arn
  #count =2
  #target_id        = aws_instance.newec2[count.index].id
  target_id         = aws_instance.server1.id
  port              = 80
}

resource "aws_lb_listener" "front_end" {
  load_balancer_arn = aws_lb.test.arn
  port              = "80"
  protocol          = "HTTP"
  default_action {
    type            = "forward"
    target_group_arn = aws_lb_target_group.test.arn
  }
  
}

# Output Load Balancer DNS

output "lb_url" {
  value = aws_lb.test.dns_name
}

