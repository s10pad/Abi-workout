provider "aws" {
    region = "us-east-1"
}

variable "ami" {
  description = "AMI for the instance"
}
variable "instance_type" {
  description = "Type of the instance"
  type = map(string)

  default = {
    "dev" = "t2.micro"
    "prod" = "t2.medium"
    "stage" = "t2.small"
  }

}


module "ec2_instance" {
  source = "./modules/ec2_instance"
  ami = var.ami
  instance_type = lookup(var.instance_type, terraform.workspace, "t2.micro")
}
