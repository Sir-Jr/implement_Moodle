# Módulo database: RDS PostgreSQL 15 em subnets privadas, acessível só pelo sg-db.
# TODO: Em produção, usar Multi-AZ, deletion_protection = true e snapshot final

# DB Subnet Group: as duas subnets privadas (AZs diferentes), exigência do RDS.
resource "aws_db_subnet_group" "main" {
  name        = "${var.project_name}-db-subnets"
  description = "Subnets privadas do RDS do Moodle"
  subnet_ids  = var.private_subnet_ids

  tags = {
    Name = "${var.project_name}-db-subnets"
  }
}

# Parameter group próprio para obrigar conexões cifradas (rds.force_ssl = 1).
# O Moodle conecta pelo libpq, cujo sslmode padrão ("prefer") já negocia TLS com o RDS.
resource "aws_db_parameter_group" "main" {
  name        = "${var.project_name}-pg15"
  family      = "postgres15"
  description = "PostgreSQL 15 do Moodle com SSL obrigatorio"

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  tags = {
    Name = "${var.project_name}-pg15"
  }
}

resource "aws_db_instance" "main" {
  identifier     = "${var.project_name}-db"
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password
  port     = 5432

  # Rede: privado, na mesma AZ da EC2 (evita tráfego inter-AZ), só o sg-db.
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.rds_security_group_id]
  availability_zone      = var.availability_zone
  publicly_accessible    = false
  multi_az               = false

  parameter_group_name       = aws_db_parameter_group.main.name
  auto_minor_version_upgrade = true

  # Backup e manutenção (horários em UTC, madrugada no Brasil).
  backup_retention_period = var.backup_retention_period
  backup_window           = "06:00-06:30"
  maintenance_window      = "sun:07:00-sun:07:30"
  copy_tags_to_snapshot   = true

  # Ambiente de laboratório: o destroy precisa funcionar no fim da sessão.
  skip_final_snapshot = true
  deletion_protection = false
  apply_immediately   = true

  tags = {
    Name = "${var.project_name}-db"
  }
}
