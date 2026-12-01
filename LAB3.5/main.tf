# On récupère un VPC déjà existant.
# `var.vpc_id` vient de variables.tf : Terraform ne crée donc pas de nouveau VPC.
data "aws_vpc" "main" {
  id = var.vpc_id
}

# On récupère le subnet existant dans lequel l'instance sera placée.
# C'est une datasource : elle lit les informations AWS sans créer de subnet.
data "aws_subnet" "main" {
  id = var.subnet_id
}

# Datasource ajoutée pour rechercher automatiquement une AMI Amazon Linux.
# Cela évite de saisir directement un identifiant ami-... qui peut changer.
data "aws_ami" "amazon_linux" {
  # Si plusieurs AMI correspondent, on choisit la plus récente.
  most_recent = true

  # Seules les images publiées par le compte officiel Amazon sont retenues.
  owners = ["amazon"]

  # Recherche une AMI Amazon Linux 2023 en architecture x86_64.
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  # L'AMI doit utiliser la virtualisation HVM, adaptée à EC2.
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Création du security group dans le VPC récupéré plus haut.
resource "aws_security_group" "ec2" {
  # Le nom est configurable grâce à la variable `name`.
  name = "${var.name}-sg"
  # AWS accepte uniquement des caractères ASCII dans GroupDescription.
  description = "Autorise la connexion SSH a l instance du LAB3.5"
  vpc_id      = data.aws_vpc.main.id

  # Autorise les connexions SSH sur le port 22.
  # La variable ssh_cidr permet de limiter les adresses autorisées.
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.ssh_cidr]
  }

  # Autorise l'instance à établir des connexions sortantes vers Internet.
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

# Création de l'instance EC2.
resource "aws_instance" "lab3_5" {
  # L'AMI est récupérée par la datasource, au lieu d'être écrite en dur.
  ami = data.aws_ami.amazon_linux.id

  # Le type de l'instance est configurable, par exemple t2.micro ou t3.micro.
  instance_type = var.instance_type

  # L'instance utilise le subnet récupéré par la datasource.
  subnet_id = data.aws_subnet.main.id

  # Association du security group créé ci-dessus.
  vpc_security_group_ids = [aws_security_group.ec2.id]

  # Key pair AWS utilisée pour la connexion SSH.
  key_name = var.key_name

  # Demande automatiquement une adresse IP publique à AWS.
  associate_public_ip_address = true

  tags = {
    # Le nom de l'instance est configurable via la variable `name`.
    Name = var.name
  }
}
