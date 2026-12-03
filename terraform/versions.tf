# Versões do Terraform e do provider AWS usadas no desafio
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    # Governança: todo recurso fica rastreável a um projeto, ambiente e classificação de dados (LGPD).
    tags = {
      Project            = var.project_name
      Owner              = var.owner
      Environment        = var.environment
      DataClassification = "confidencial-dados-pessoais"
      ManagedBy          = "terraform"
    }
  }
}
