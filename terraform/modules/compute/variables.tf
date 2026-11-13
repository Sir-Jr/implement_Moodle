# Entradas do módulo compute.
# TODO: Adicionar variável para o nome do instance profile (padrão LabRole) usado no data source

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
}

variable "ec2_public_key" {
  description = "Chave pública SSH do aws_key_pair"
  type        = string
}

variable "public_subnet_id" {
  description = "Subnet pública onde a EC2 será criada"
  type        = string
}

variable "ec2_security_group_id" {
  description = "Security group da EC2"
  type        = string
}

variable "rds_endpoint" {
  description = "Endpoint do RDS, injetado no .env do Moodle pelo user_data.sh"
  type        = string
}

variable "db_name" {
  description = "Nome do banco de dados do Moodle"
  type        = string
}

variable "db_username" {
  description = "Usuário do banco usado pelo Moodle"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Senha do banco usada pelo Moodle"
  type        = string
  sensitive   = true
}
