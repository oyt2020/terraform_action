provider "aws" {
	region = "ap-northeast-2"
}

data "aws_ami" "amazon_linux_2023" {
	most_recent = true
	
	filter {
		name = "name"
		values = ["al2023-ami-2023.*-x86_64"]
	}
	
	filter {
		name = "virtualization-type"
		values = ["hvm"]
	}
	
	owners = ["amazon"]
}

data "aws_vpc" "default_vpc" {
	filter {
		name = "name"
		values = ["default"]
	}
}

resource "aws_security_group" "web" {
	name = "web"
	description = "Allow web inbound traffic"
	vpc_id = data.aws_vpc.default_vpc.id
	
	ingerss {
		description = "Web from VPC"
		from_port = 0
		to_port = 0
		protocol = "tcp"
		cidr_blocks = ["0.0.0.0/0"]
	}
	
	egress {
		from_port = 0
		to_port = 0
		protocol = "-1"
		cidr_blocks = ["0.0.0.0/0"]
	}
	
	tags = {
		Name = "allow_web"
	}
}

data "aws_subnet" "public_subnet" {
	filter {
		name = "vpc-id"
		values = [data.aws_vpc.default_vpc.id]
	}
	
	filter {
		name = "abailability-zone"
		values = ["ap-northeast-2a"]
	}
}

resource "aws_instance" "ec2" {
	ami = data.aws_ami.amazon_linux_2023.id
	instance_type = "t3.micro"
	key_name = "kakao-mac"
	vpc_security_group_ids = [aws_security_group.web.id]
	subnet_id = data.aws_subnet.public_subnet.id
	availabilty_zone = "ap-northeast-2a"
	
	tags = {
		Name = "github-action"
	}
}
