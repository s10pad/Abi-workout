provider "aws" {
  region = "us-east-1"
}

variable "cidr_block" {
  default = "10.0.0.0/16"
}

resource "aws_key_pair" "maxkey" {
    key_name   = "maxkey"
    public_key = file("~/.ssh/id_rsa.pub")
  
}

resource "aws_vpc" "myvpc" {
  cidr_block = var.cidr_block
}

resource "aws_subnet" "mysubnet" {
  vpc_id            = aws_vpc.myvpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true
}


resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.myvpc.id
}

resource "aws_route_table" "RT" {
  vpc_id = aws_vpc.myvpc.id

    route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "rta" {
  subnet_id      = aws_subnet.mysubnet.id
  route_table_id = aws_route_table.RT.id
}

resource "aws_security_group" "webSg" {
  name   = "web"
  vpc_id = aws_vpc.myvpc.id

  ingress {
    description = "HTTP from VPC"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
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
    Name = "Web-sg"
  }
}

resource "aws_instance" "server" {
  ami           = "ami-0c94855ba95c71c99"
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.mysubnet.id
  key_name      = aws_key_pair.maxkey.key_name

  vpc_security_group_ids = [aws_security_group.webSg.id]

  tags = {
    Name = "Web-Server"
  }

     connection {
  type        = "ssh"
  user        = "ec2-user"
    private_key = file("~/.ssh/id_rsa")
    host        = self.public_ip
        }


        provisioner "file" {
  source      = "app.py"
  destination = "/tmp/app.py"
}

provisioner "remote-exec" {
  inline = [
    "echo 'Hello from the remote instance'",
    "sudo yum update -y",
    "sudo yum install python3 -y",
    "python3 /tmp/app.py &"
  ]
}
  
}






