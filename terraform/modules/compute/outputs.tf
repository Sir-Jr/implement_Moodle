# Saídas do módulo compute.
# TODO: Expor o ID da AMI usada, para auditoria de versão

output "public_ip" {
  description = "IP público da EC2 do Moodle"
  value       = aws_instance.moodle.public_ip
}

output "public_dns" {
  description = "DNS público da EC2 (é o wwwroot do Moodle)"
  value       = aws_instance.moodle.public_dns
}

output "instance_id" {
  description = "ID da instância EC2"
  value       = aws_instance.moodle.id
}
