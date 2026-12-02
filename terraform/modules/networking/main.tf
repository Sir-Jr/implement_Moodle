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

# ---------------------------------------------------------------------------
# Subnets (tarefa 3). Os CIDRs derivam de var.vpc_cidr: com 10.0.0.0/16 resultam em
# 10.0.1.0/24 e 10.0.2.0/24 (públicas) e 10.0.101.0/24 e 10.0.102.0/24 (privadas).
# ---------------------------------------------------------------------------
resource "aws_subnet" "public_a" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 1)
  availability_zone       = data.aws_availability_zones.available.names[0]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-a"
  }
}

resource "aws_subnet" "public_b" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = cidrsubnet(var.vpc_cidr, 8, 2)
  availability_zone       = data.aws_availability_zones.available.names[1]
  map_public_ip_on_launch = true

  tags = {
    Name = "${var.project_name}-public-b"
  }
}

resource "aws_subnet" "private_a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 101)
  availability_zone = data.aws_availability_zones.available.names[0]

  tags = {
    Name = "${var.project_name}-private-a"
  }
}

resource "aws_subnet" "private_b" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, 102)
  availability_zone = data.aws_availability_zones.available.names[1]

  tags = {
    Name = "${var.project_name}-private-b"
  }
}

# ---------------------------------------------------------------------------
# Internet Gateway e route tables (tarefa 4)
# ---------------------------------------------------------------------------
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# Pública: saída para a Internet pelo IGW.
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-rt-public"
  }
}

resource "aws_route_table_association" "public_a" {
  subnet_id      = aws_subnet.public_a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_b" {
  subnet_id      = aws_subnet.public_b.id
  route_table_id = aws_route_table.public.id
}

# Privada: só a rota local, criada pela AWS. Sem NAT e sem IGW, de propósito.
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-rt-private"
  }
}

resource "aws_route_table_association" "private_a" {
  subnet_id      = aws_subnet.private_a.id
  route_table_id = aws_route_table.private.id
}

resource "aws_route_table_association" "private_b" {
  subnet_id      = aws_subnet.private_b.id
  route_table_id = aws_route_table.private.id
}

# ---------------------------------------------------------------------------
# Security groups (tarefas 5, 6 e 7)
# ---------------------------------------------------------------------------
resource "aws_security_group" "sg_app" {
  name        = "${var.project_name}-sg-app"
  description = "EC2 do Moodle: HTTP publico e SSH opcional restrito a um IP"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP publico do Moodle"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Regra 22 só existe quando ssh_allowed_cidr é informado (um /32 validado em variables.tf).
  dynamic "ingress" {
    for_each = var.ssh_allowed_cidr != "" ? [var.ssh_allowed_cidr] : []
    content {
      description = "SSH administrativo"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = [ingress.value]
    }
  }

  egress {
    description = "Saida liberada (dnf, git clone, imagens Docker e RDS)"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-app"
  }
}

resource "aws_security_group" "sg_db" {
  name        = "${var.project_name}-sg-db"
  description = "RDS PostgreSQL: 5432 somente a partir do sg-app"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "PostgreSQL somente da EC2 do Moodle"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.sg_app.id]
  }

  # Lista vazia de propósito: o banco não inicia conexões. A AWS cria um egress "allow all"
  # em todo SG novo; o Terraform o remove, e egress = [] mantém zero regras também contra drift.
  egress = []

  tags = {
    Name = "${var.project_name}-sg-db"
  }
}

# TODO: Habilitar VPC Flow Logs para auditoria de rede (fora do escopo do Learner Lab)
