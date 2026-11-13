# Módulo networking: camada de rede do Moodle na AWS.

# TODO: aws_vpc com var.vpc_cidr e enable_dns_hostnames = true
# TODO: aws_subnet pública 10.0.1.0/24 em us-east-1a com map_public_ip_on_launch = true
# TODO: duas aws_subnet privadas (10.0.2.0/24 em us-east-1a e 10.0.3.0/24 em us-east-1b) para o subnet group do RDS
# TODO: aws_internet_gateway, aws_route_table com 0.0.0.0/0 -> IGW e a associação com a subnet pública
# TODO: aws_security_group da EC2 (80 aberto, 22 só de var.ssh_allowed_cidr, egresso liberado)
# TODO: aws_security_group do RDS (5432 só a partir do SG da EC2)
