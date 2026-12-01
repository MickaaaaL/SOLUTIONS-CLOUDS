variable "aws_region" {
  description = "Région AWS dans laquelle créer l'ASG."
  type        = string
  default     = "eu-west-3"
}

variable "vpc_id" {
  description = "Identifiant du VPC existant à utiliser."
  type        = string
  default     = "vpc-01b6138c71cc82aba"
}

variable "subnet_id" {
  description = "Identifiant du subnet existant à utiliser."
  type        = string
  default     = "subnet-0855fbfcf29f845c3"
}

variable "name" {
  description = "Nom de l'Auto Scaling Group et des instances."
  type        = string
  default     = "lab4-asg-micka"

  validation {
    condition     = trimspace(var.name) != ""
    error_message = "name ne doit pas être vide."
  }
}

variable "instance_type" {
  description = "Type des instances EC2 créées par l'ASG."
  type        = string
  default     = "t2.micro"
}

variable "key_name" {
  description = "Nom de la key pair SSH déjà créée dans AWS."
  type        = string
}

variable "ssh_cidr" {
  description = "Adresse IP ou réseau autorisé à se connecter en SSH."
  type        = string
  default     = "0.0.0.0/0"
}

variable "asg_min_size" {
  description = "Nombre minimum d'instances dans l'ASG."
  type        = number

  validation {
    condition     = var.asg_min_size >= 0
    error_message = "asg_min_size doit être supérieur ou égal à 0."
  }
}

variable "asg_max_size" {
  description = "Nombre maximum d'instances dans l'ASG."
  type        = number

  validation {
    condition     = var.asg_max_size >= 1
    error_message = "asg_max_size doit être supérieur ou égal à 1."
  }
}
