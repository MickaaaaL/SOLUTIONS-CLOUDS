terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # État Terraform partagé dans S3 et verrouillé avec DynamoDB.
  backend "s3" {
    bucket         = "terraform-state-w9e85"
    key            = "global/s3/student_21/terraform.tfstate"
    region         = "eu-west-3"
    dynamodb_table = "terraform-up-and-running-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
}
