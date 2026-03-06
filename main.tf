provider "aws" {
  region = "ap-northeast-2"
}

# AMI 데이터 소스 (정상)
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["amazon"]
}

# 기본 VPC 가져오기 (수정: default = true 사용)
data "aws_vpc" "default_vpc" {
  default = true
}

# 보안 그룹 (수정: ingress 오타 및 포트 설정)
resource "aws_security_group" "web" {
  name        = "web-sg-github-actions"
  description = "Allow web inbound traffic"
  vpc_id      = data.aws_vpc.default_vpc.id
  
  ingress {
    description = "HTTP from VPC"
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
  
  tags = {
    Name = "allow_web"
  }
}

# 서브넷 데이터 소스 (수정: 스펠링 오타)
data "aws_subnet" "public_subnet" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default_vpc.id]
  }
  
  filter {
    name   = "availability-zone" # abailability -> availability
    values = ["ap-northeast-2a"]
  }
}

# EC2 인스턴스 (수정: 스펠링 오타)
resource "aws_instance" "ec2" {
  ami                    = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  key_name               = "kakao-mac"
  vpc_security_group_ids = [aws_security_group.web.id]
  subnet_id              = data.aws_subnet.public_subnet.id
  availability_zone      = "ap-northeast-2a" # availabilty -> availability
  
  tags = {
    Name = "github-action-ec2"
  }
}
