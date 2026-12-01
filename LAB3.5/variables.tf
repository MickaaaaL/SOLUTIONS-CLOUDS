variable "aws_region" {
  description = "Région AWS dans laquelle créer l'instance."
  type        = string
  default     = "eu-west-3"
}

variable "vpc_id" {
  description = "Identifiant du VPC existant à utiliser."
  type        = string
  default     = "vpc-01b6138c71cc82aba"
}

variable "subnet_id" {
  description = "Identifiant du subnet existant à récupérer via datasource."
  type        = string
  default     = "subnet-0855fbfcf29f845c3"
}

variable "name" {
  description = "Nom configurable de l'instance EC2 et du security group."
  type        = string
  default     = "lab3-5-ec2-micka"

  validation {
    condition     = trimspace(var.name) != ""
    error_message = "name ne doit pas être vide."
  }
}

variable "instance_type" {
  description = "Type configurable de l'instance EC2."
  type        = string
  default     = "t2.micro"

  validation {
    condition     = trimspace(var.instance_type) != ""
    error_message = "instance_type ne doit pas être vide."
  }
}

variable "key_name" {
  description = "Nom de la key pair SSH déjà créée dans AWS."
  type        = string
}

variable "private_key_path" {
  description = "Chemin local vers la clé privée SSH."
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "ssh_cidr" {
  description = "Adresse IP ou réseau autorisé à se connecter en SSH."
  type        = string
  default     = "0.0.0.0/0"
}
