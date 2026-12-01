# Récupération du VPC et du subnet existants.
data "aws_vpc" "main" {
  id = var.vpc_id
}

data "aws_subnet" "main" {
  id = var.subnet_id
}

# Recherche automatique de la dernière AMI Amazon Linux 2023 x86_64.
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Pare-feu utilisé par toutes les instances créées par l'ASG.
resource "aws_security_group" "ec2" {
  name        = "${var.name}-sg"
  description = "Autorise la connexion SSH a l ASG du LAB4"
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
    Name = var.name
  }
}

# Modèle utilisé par l'Auto Scaling Group pour créer chaque instance.
resource "aws_launch_template" "ec2" {
  name_prefix   = "${var.name}-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name      = var.key_name

  network_interfaces {
    associate_public_ip_address = true
    security_groups             = [aws_security_group.ec2.id]
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = var.name
    }
  }
}

# L'ASG maintient le nombre d'instances entre min_size et max_size.
resource "aws_autoscaling_group" "ec2" {
  name                = var.name
  min_size            = var.asg_min_size
  max_size            = var.asg_max_size
  desired_capacity    = var.asg_min_size
  vpc_zone_identifier = [data.aws_subnet.main.id]

  lifecycle {
    precondition {
      condition     = var.asg_max_size >= var.asg_min_size
      error_message = "asg_max_size doit être supérieur ou égal à asg_min_size."
    }
  }

  launch_template {
    id      = aws_launch_template.ec2.id
    version = "$Latest"
  }

  health_check_type         = "EC2"
  health_check_grace_period = 300

  tag {
    key                 = "Name"
    value               = var.name
    propagate_at_launch = true
  }
}
