# Entradas do módulo networking.
# TODO: Tornar as AZs configuráveis em vez de fixar us-east-1a e us-east-1b

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "CIDR autorizado na porta 22 do security group da EC2"
  type        = string
}
