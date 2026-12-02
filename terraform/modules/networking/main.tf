# Módulo networking: camada de rede do Moodle na AWS.

# Data source para obter as AZs disponíveis dinamicamente
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC principal com suporte a DNS
resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# TODO: duas aws_subnet públicas (10.0.1.0/24 e 10.0.2.0/24, nas duas primeiras AZs) com map_public_ip_on_launch = true
# TODO: duas aws_subnet privadas (10.0.101.0/24 e 10.0.102.0/24, nas duas primeiras AZs) para o subnet group do RDS
# TODO: aws_internet_gateway, aws_route_table com 0.0.0.0/0 -> IGW e a associação com as duas subnets públicas
# TODO: aws_security_group sg-app (80 aberto, 22 só de var.ssh_allowed_cidr, egresso liberado)
# TODO: aws_security_group sg-db (5432 só a partir do sg-app, sem nenhuma origem externa)
