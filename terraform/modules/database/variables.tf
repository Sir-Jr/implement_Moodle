# Entradas do módulo database.
# TODO: Adicionar variáveis para instance_class e allocated_storage se for preciso variar o tamanho

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs das duas subnets privadas (AZs diferentes) do subnet group"
  type        = list(string)
}

variable "rds_security_group_id" {
  description = "Security group que libera a porta 5432 só para a EC2"
  type        = string
}

variable "db_name" {
  description = "Nome do banco de dados do Moodle"
  type        = string
}

variable "db_username" {
  description = "Usuário mestre do RDS"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "Senha do usuário mestre do RDS"
  type        = string
  sensitive   = true
}
