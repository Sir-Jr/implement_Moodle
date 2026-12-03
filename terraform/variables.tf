# Variáveis raiz do projeto. Os valores reais ficam no terraform.tfvars (ignorado pelo git),
# criado a partir do terraform.tfvars.example.
# TODO: Adicionar validações (validation {}) para CIDRs e tipos de instância

variable "aws_region" {
  description = "Região AWS onde a infraestrutura será criada"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
  default     = "moodle-challenge"
}

variable "owner" {
  description = "Responsável pelos recursos (tag Owner)"
  type        = string
  default     = "sirlande-martins-6325269"
}

variable "environment" {
  description = "Ambiente (tag Environment)"
  type        = string
  default     = "lab"

  validation {
    condition     = contains(["lab", "dev", "prod"], var.environment)
    error_message = "environment deve ser lab, dev ou prod."
  }
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "ec2_instance_type" {
  description = "Tipo da instância EC2 que roda o Moodle"
  type        = string
  default     = "t3.micro"
}

variable "ec2_public_key" {
  description = "Chave pública SSH usada no aws_key_pair. Vazio = sem par de chaves (acesso pelo Session Manager)"
  type        = string
  default     = ""
}

variable "ssh_allowed_cidr" {
  description = "Seu IP no formato /32 para SSH na EC2. Vazio = sem regra SSH"
  type        = string
  default     = ""

  # Repetida da variável do módulo networking: na raiz, a recusa aparece antes no plan.
  validation {
    condition = var.ssh_allowed_cidr == "" || (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      endswith(var.ssh_allowed_cidr, "/32")
    )
    error_message = "ssh_allowed_cidr deve ser vazio ou um único IPv4 no formato /32 (ex.: 203.0.113.10/32)."
  }
}

variable "db_name" {
  description = "Nome do banco de dados do Moodle no RDS"
  type        = string
  default     = "moodle"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,62}$", var.db_name))
    error_message = "db_name deve começar com letra e ter só letras, números e _ (até 63 caracteres)."
  }
}

variable "db_username" {
  description = "Usuário mestre do RDS PostgreSQL"
  type        = string
  sensitive   = true

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9_]{0,62}$", var.db_username)) && lower(var.db_username) != "rdsadmin"
    error_message = "db_username deve começar com letra, ter só letras, números e _ e não pode ser rdsadmin (reservado)."
  }
}

variable "db_password" {
  description = "Senha do usuário mestre do RDS PostgreSQL"
  type        = string
  sensitive   = true

  # Regras do RDS (8 a 128, sem / " @ e espaço) + caracteres seguros para o .env do Compose
  # e para o shell do user_data (sem $ ' ` \ #).
  validation {
    condition     = can(regex("^[A-Za-z0-9!%*+,.:;=?^_~-]{8,128}$", var.db_password))
    error_message = "db_password: 8 a 128 caracteres, só letras, números e !%*+,.:;=?^_~- (regras do RDS e do .env)."
  }
}

# -----------------------------------------------------------------------------
# Implantação do Moodle na EC2 (user_data.sh)
# -----------------------------------------------------------------------------

variable "repo_url" {
  description = "Repositório público que a EC2 clona (fork do desafio)"
  type        = string
  default     = "https://github.com/Sir-Jr/implement_Moodle.git"

  # O valor é interpolado no user_data.sh: só aceita uma URL HTTPS do GitHub, sem aspas nem $.
  validation {
    condition     = can(regex("^https://github\\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+\\.git$", var.repo_url))
    error_message = "repo_url deve ser https://github.com/<dono>/<repositorio>.git."
  }
}

variable "repo_ref" {
  description = "Branch ou tag que a EC2 clona. Até o merge na main, use a branch da feature (a main não tem o docker-compose.aws.yml)"
  type        = string
  default     = "main"

  # Interpolado no user_data.sh: o Git aceita aspas, $ e ; em nomes de branch, o que viraria comando no boot.
  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9._/-]{0,99}$", var.repo_ref))
    error_message = "repo_ref aceita só letras, números e . _ / - (até 100 caracteres)."
  }
}

variable "compose_version" {
  description = "Versão do plugin Docker Compose v2 instalada na EC2"
  type        = string
  default     = "2.29.7"

  validation {
    condition     = can(regex("^[0-9]+\\.[0-9]+\\.[0-9]+$", var.compose_version))
    error_message = "compose_version deve ser uma versão X.Y.Z (ex.: 2.29.7)."
  }
}

variable "moodle_admin_user" {
  description = "Usuário administrador do Moodle"
  type        = string
  default     = "admin"

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{2,31}$", var.moodle_admin_user))
    error_message = "moodle_admin_user: 3 a 32 caracteres minúsculos, números ou _, começando por letra."
  }
}

variable "moodle_admin_password" {
  description = "Senha do administrador do Moodle (política padrão do Moodle)"
  type        = string
  sensitive   = true

  # Política padrão do Moodle: 8+ caracteres com minúscula, maiúscula, número e símbolo.
  validation {
    condition = (
      can(regex("^[A-Za-z0-9!%*+,.:;=?^_~-]{8,64}$", var.moodle_admin_password)) &&
      can(regex("[a-z]", var.moodle_admin_password)) &&
      can(regex("[A-Z]", var.moodle_admin_password)) &&
      can(regex("[0-9]", var.moodle_admin_password)) &&
      can(regex("[!%*+,.:;=?^_~-]", var.moodle_admin_password))
    )
    error_message = "moodle_admin_password: 8 a 64 caracteres com minúscula, maiúscula, número e um de !%*+,.:;=?^_~-."
  }
}

variable "moodle_admin_email" {
  description = "E-mail do administrador do Moodle"
  type        = string
  default     = "admin@example.com"

  validation {
    condition     = can(regex("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$", var.moodle_admin_email))
    error_message = "moodle_admin_email deve ser um e-mail válido."
  }
}

variable "moodle_site_name" {
  description = "Nome exibido no site do Moodle"
  type        = string
  default     = "Moodle Challenge"

  validation {
    condition     = can(regex("^[A-Za-z0-9 ._-]{3,60}$", var.moodle_site_name))
    error_message = "moodle_site_name: 3 a 60 caracteres (letras sem acento, números, espaço, . _ -)."
  }
}
