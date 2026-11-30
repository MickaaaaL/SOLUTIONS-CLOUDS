variable "aws_region" {
  description = "Région AWS dans laquelle créer l'instance."
  type        = string
  default     = "eu-west-3"

  validation {
    condition     = contains(["eu-west-1", "eu-west-3", "eu-north-1"], var.aws_region)
    error_message = "La région doit être eu-west-1, eu-west-3 ou eu-north-1."
  }
}

variable "vpc_id" {
  description = "Identifiant du VPC existant à utiliser."
  type        = string
  default     = "vpc-01b6138c71cc82aba"

  validation {
    condition     = can(regex("^vpc-[a-z0-9]+$", var.vpc_id))
    error_message = "vpc_id doit être un identifiant VPC AWS valide."
  }
}

variable "subnet_id" {
  description = "Identifiant du subnet existant dans lequel créer l'instance."
  type        = string
  default     = "subnet-0855fbfcf29f845c3"

  validation {
    condition     = can(regex("^subnet-[a-z0-9]+$", var.subnet_id))
    error_message = "subnet_id doit être un identifiant de subnet AWS valide."
  }
}

variable "ami" {
  description = "Identifiant de l'image AMI Amazon Linux à utiliser."
  type        = string
  default     = "ami-092c64119783c2f31"

  validation {
    condition     = can(regex("^ami-[a-z0-9]+$", var.ami))
    error_message = "ami doit être un identifiant AMI AWS valide."
  }
}

variable "instance_type" {
  description = "Type de l'instance EC2."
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

  validation {
    condition     = trimspace(var.key_name) != ""
    error_message = "key_name doit contenir le nom d'une key pair AWS existante."
  }
}

variable "private_key_path" {
  description = "Chemin local vers la clé privée SSH, utilisé uniquement dans l'output de connexion."
  type        = string
  default     = "~/.ssh/id_rsa"
}

variable "ssh_cidr" {
  description = "Adresse IP ou réseau autorisé à se connecter en SSH."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr))
    error_message = "ssh_cidr doit être un bloc CIDR valide. Pour plus de sécurité, utilisez votre IP publique suivie de /32."
  }
}
