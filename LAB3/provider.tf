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
