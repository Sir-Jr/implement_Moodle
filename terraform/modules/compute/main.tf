# Módulo compute: EC2 com Docker que sobe o Moodle no boot, apontando para o RDS.
# TODO: Em produção, trocar a EC2 única por Launch Template + Auto Scaling Group atrás de um ALB

# AMI Amazon Linux 2023 mais recente (x86_64), em vez de um ID fixo que expira.
data "aws_ami" "al2023" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Par de chaves só existe se uma chave pública for informada (SSH é opcional).
resource "aws_key_pair" "main" {
  count = var.ec2_public_key != "" ? 1 : 0

  key_name   = "${var.project_name}-key"
  public_key = var.ec2_public_key
}

resource "aws_instance" "moodle" {
  ami                         = data.aws_ami.al2023.id
  instance_type               = var.instance_type
  subnet_id                   = var.public_subnet_id
  vpc_security_group_ids      = [var.ec2_security_group_id]
  associate_public_ip_address = true
  key_name                    = var.ec2_public_key != "" ? aws_key_pair.main[0].key_name : null

  # Perfil pré-existente do Learner Lab: o Lab não permite criar roles IAM.
  iam_instance_profile = "LabInstanceProfile"

  root_block_device {
    volume_type           = "gp3"
    volume_size           = var.root_volume_size
    encrypted             = true
    delete_on_termination = true
  }

  # IMDSv2 obrigatório; hop limit 1 impede que os contêineres alcancem o serviço de metadados.
  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  user_data = templatefile("${path.module}/user_data.sh", {
    repo_url              = var.repo_url
    repo_ref              = var.repo_ref
    compose_version       = var.compose_version
    db_host               = var.db_host
    db_port               = var.db_port
    db_name               = var.db_name
    db_username           = var.db_username
    db_password           = var.db_password
    moodle_admin_user     = var.moodle_admin_user
    moodle_admin_password = var.moodle_admin_password
    moodle_admin_email    = var.moodle_admin_email
    moodle_site_name      = var.moodle_site_name
  })
  user_data_replace_on_change = true

  tags = {
    Name = "${var.project_name}-app"
  }
}
