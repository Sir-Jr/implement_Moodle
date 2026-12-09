# Saídas do módulo database, consumidas pelo módulo compute (user_data.sh) e pela raiz.
# TODO: Expor o ARN do RDS se for preciso integrar com outros serviços

output "db_host" {
  description = "Hostname do RDS (sem a porta)"
  value       = aws_db_instance.main.address
}

output "db_port" {
  description = "Porta do PostgreSQL"
  value       = aws_db_instance.main.port
}

output "db_name" {
  description = "Nome do banco do Moodle"
  value       = aws_db_instance.main.db_name
}

output "db_username" {
  description = "Usuário mestre do RDS"
  value       = aws_db_instance.main.username
  sensitive   = true
}

output "db_password" {
  description = "Senha do usuário mestre (repassada da variável; nunca exibida)"
  value       = var.db_password
  sensitive   = true
}

output "db_endpoint" {
  description = "Endpoint host:porta do RDS, para diagnóstico"
  value       = aws_db_instance.main.endpoint
}
