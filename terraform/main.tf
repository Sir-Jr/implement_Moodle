# Composição dos três módulos do desafio: networking -> database -> compute.

# Rede: VPC, 2 subnets públicas + 2 privadas, IGW, route tables e os security groups sg-app e sg-db.
module "networking" {
  source           = "./modules/networking"
  project_name     = var.project_name
  vpc_cidr         = var.vpc_cidr
  ssh_allowed_cidr = var.ssh_allowed_cidr
}

# Banco: RDS PostgreSQL 15 privado, nas subnets privadas, na mesma AZ da EC2.
module "database" {
  source                = "./modules/database"
  project_name          = var.project_name
  private_subnet_ids    = module.networking.private_subnet_ids
  rds_security_group_id = module.networking.rds_security_group_id
  availability_zone     = module.networking.availability_zones[0]
  db_name               = var.db_name
  db_username           = var.db_username
  db_password           = var.db_password
}

# Aplicação: EC2 na 1ª subnet pública, que instala o Docker e sobe o Moodle apontando para o RDS.
module "compute" {
  source                = "./modules/compute"
  project_name          = var.project_name
  instance_type         = var.ec2_instance_type
  ec2_public_key        = var.ec2_public_key
  public_subnet_id      = module.networking.public_subnet_ids[0]
  ec2_security_group_id = module.networking.ec2_security_group_id

  repo_url        = var.repo_url
  repo_ref        = var.repo_ref
  compose_version = var.compose_version

  db_host     = module.database.db_host
  db_port     = module.database.db_port
  db_name     = module.database.db_name
  db_username = module.database.db_username
  db_password = module.database.db_password

  moodle_admin_user     = var.moodle_admin_user
  moodle_admin_password = var.moodle_admin_password
  moodle_admin_email    = var.moodle_admin_email
  moodle_site_name      = var.moodle_site_name
}

# TODO: Configurar backend remoto (S3 + DynamoDB) quando o ambiente permitir ler Object Lock
