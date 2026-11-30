terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Les credentials AWS sont lus depuis l'environnement AWS CLI ou les variables
# AWS_ACCESS_KEY_ID et AWS_SECRET_ACCESS_KEY. Ils ne doivent pas être écrits ici.
provider "aws" {
  region = var.aws_region
}

# Ces data sources vérifient que le VPC et le subnet fournis existent.
# Aucun nouveau VPC n'est créé par ce lab.
data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_subnet" "main" {
  id = var.subnet_id
}

# Le security group est créé dans le VPC existant pour autoriser SSH.
resource "aws_security_group" "ec2" {
  name        = "lab3-ec2-ssh"
  description = "Autorise la connexion SSH à l'instance du LAB3"
  vpc_id      = data.aws_vpc.main.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  egress {
    description = "Autorise les connexions sortantes"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "lab3-ec2-ssh"
  }
}

resource "aws_instance" "lab3" {
  ami                         = var.ami
  instance_type               = var.instance_type
  subnet_id                   = data.aws_subnet.main.id
  vpc_security_group_ids      = [aws_security_group.ec2.id]
  key_name                    = var.key_name
  associate_public_ip_address = true

  tags = {
    Name = "lab3-ec2"
  }
}
