# Entradas do módulo compute.
# TODO: Aceitar uma imagem pronta do ECR (variável image_uri) para não construir a imagem no boot

variable "project_name" {
  description = "Prefixo usado nos nomes e tags dos recursos"
  type        = string
}

variable "instance_type" {
  description = "Tipo da instância EC2"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = contains(["t3.micro", "t3.small", "t3.medium"], var.instance_type)
    error_message = "instance_type deve ser t3.micro, t3.small ou t3.medium (tipos usados no Learner Lab)."
  }
}

variable "root_volume_size" {
  description = "Tamanho do disco raiz em GB (imagem do Moodle + swap de 2 GiB)"
  type        = number
  default     = 20
}

variable "ec2_public_key" {
  description = "Chave pública SSH do aws_key_pair. Vazio = sem par de chaves"
  type        = string
  default     = ""
}

variable "public_subnet_id" {
  description = "Subnet pública onde a EC2 será criada"
  type        = string
}

variable "ec2_security_group_id" {
  description = "Security group da EC2 (sg-app)"
  type        = string
}

variable "repo_url" {
  description = "Repositório público clonado pela EC2 (contém docker/)"
  type        = string
}

variable "repo_ref" {
  description = "Branch ou tag clonada pela EC2"
  type        = string
}

variable "compose_version" {
  description = "Versão do plugin Docker Compose v2 instalada na EC2"
  type        = string
}

variable "db_host" {
  description = "Host do RDS, gravado no .env do Moodle pelo user_data.sh"
  type        = string
}

variable "db_port" {
  description = "Porta do RDS"
  type        = number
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

variable "moodle_admin_user" {
  description = "Usuário administrador do Moodle"
  type        = string
}

variable "moodle_admin_password" {
  description = "Senha do administrador do Moodle"
  type        = string
  sensitive   = true
}

variable "moodle_admin_email" {
  description = "E-mail do administrador do Moodle"
  type        = string
}

variable "moodle_site_name" {
  description = "Nome exibido no site do Moodle"
  type        = string
}
