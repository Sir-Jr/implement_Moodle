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
  description = "Chave pública SSH usada no aws_key_pair"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "Seu IP no formato /32 para SSH na EC2. Vazio = sem regra SSH (validado no módulo networking)"
  type        = string
  default     = ""
}

variable "db_name" {
  description = "Nome do banco de dados do Moodle no RDS"
  type        = string
  default     = "moodle"
}

variable "db_username" {
  description = "Usuário mestre do RDS PostgreSQL"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Senha do usuário mestre do RDS PostgreSQL"
  type        = string
  sensitive   = true
}
