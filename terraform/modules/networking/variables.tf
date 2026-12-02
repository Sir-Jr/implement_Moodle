# Entradas do módulo networking.
# TODO: Aceitar uma lista de IPs /32 para SSH (hoje é um único IP)

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "vpc_cidr" {
  description = "Bloco CIDR da VPC"
  type        = string
}

variable "ssh_allowed_cidr" {
  description = "IP autorizado na porta 22 do sg-app, no formato /32. Vazio = nenhuma regra SSH."
  type        = string
  default     = ""

  # Aceita só vazio ou um único IPv4 /32: recusa qualquer /0 e faixas largas (Req 8.3 da Spec).
  validation {
    condition = var.ssh_allowed_cidr == "" || (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      endswith(var.ssh_allowed_cidr, "/32")
    )
    error_message = "ssh_allowed_cidr deve ser vazio ou um único IPv4 no formato /32 (ex.: 203.0.113.10/32)."
  }
}
