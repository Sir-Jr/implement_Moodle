# Entradas do módulo database.
# TODO: Ler a senha do AWS Secrets Manager quando o ambiente permitir

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "private_subnet_ids" {
  description = "IDs das duas subnets privadas (AZs diferentes) do subnet group"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "O DB Subnet Group exige pelo menos duas subnets, em AZs diferentes."
  }
}

variable "rds_security_group_id" {
  description = "Security group que libera a porta 5432 só para a EC2"
  type        = string
}

variable "availability_zone" {
  description = "AZ do RDS Single-AZ; a mesma da EC2, para não haver tráfego entre AZs"
  type        = string
}

variable "engine_version" {
  description = "Versão do PostgreSQL (major); o RDS escolhe a minor mais recente"
  type        = string
  default     = "15"
}

variable "instance_class" {
  description = "Classe da instância RDS"
  type        = string
  default     = "db.t3.micro"
}

variable "allocated_storage" {
  description = "Armazenamento em GB (gp3 no RDS exige no mínimo 20)"
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20 && var.allocated_storage <= 100
    error_message = "allocated_storage deve ficar entre 20 e 100 GB (mínimo do gp3 e teto de custo do Lab)."
  }
}

variable "backup_retention_period" {
  description = "Dias de retenção dos backups automáticos (0 desliga)"
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_period >= 0 && var.backup_retention_period <= 7
    error_message = "backup_retention_period deve ficar entre 0 e 7 dias."
  }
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
