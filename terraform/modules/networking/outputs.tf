# Saídas do módulo networking (tarefa 8), consumidas pelos módulos compute e database.
# TODO: Expor os CIDRs das subnets caso outro módulo precise deles

output "vpc_id" {
  description = "ID da VPC do projeto"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "IDs das duas subnets públicas (1ª e 2ª AZ)"
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  description = "IDs das duas subnets privadas (1ª e 2ª AZ), usadas no DB Subnet Group"
  value       = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "ec2_security_group_id" {
  description = "ID do sg-app (EC2 do Moodle)"
  value       = aws_security_group.sg_app.id
}

output "rds_security_group_id" {
  description = "ID do sg-db (RDS PostgreSQL)"
  value       = aws_security_group.sg_db.id
}

output "availability_zones" {
  description = "As duas AZs usadas (índice 0 = AZ da EC2 e do RDS; índice 1 = 2ª AZ do DB Subnet Group)"
  value       = [data.aws_availability_zones.available.names[0], data.aws_availability_zones.available.names[1]]
}
