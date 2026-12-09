# Outputs finais do projeto (terraform output depois do apply).
# TODO: Expor a URL do Pricing/Budgets se o ambiente passar a permitir

output "moodle_url" {
  description = "URL do Moodle (o DNS público da EC2 é o wwwroot)"
  value       = "http://${module.compute.public_dns}"
}

output "public_ip" {
  description = "IP público da EC2"
  value       = module.compute.public_ip
}

output "public_dns" {
  description = "DNS público da EC2, usado no scripts/health-check.sh"
  value       = module.compute.public_dns
}

output "ec2_public_dns" {
  description = "DNS público da EC2 (nome pedido pela rubrica do template)"
  value       = module.compute.public_dns
}

output "rds_endpoint" {
  description = "Endpoint host:porta do RDS (só alcançável de dentro da VPC)"
  value       = module.database.db_endpoint
}

output "vpc_id" {
  description = "ID da VPC"
  value       = module.networking.vpc_id
}
