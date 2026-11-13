# Módulo database: RDS PostgreSQL 15 em subnet privada.

# TODO: aws_db_subnet_group com var.private_subnet_ids
# TODO: aws_db_instance postgres 15, db.t3.micro, 20 GB, publicly_accessible = false,
#       vpc_security_group_ids = [var.rds_security_group_id] e skip_final_snapshot = true (ambiente de lab)
