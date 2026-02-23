provider "aws" {
    region = "us-east-1"
}

variable "ami" {
  description = "AMI for the instance"
}
variable "instance_type" {
  description = "Type of the instance"

}


resource "aws_instance" "max1" {
    ami = var.ami
    instance_type = var.instance_type
  
}