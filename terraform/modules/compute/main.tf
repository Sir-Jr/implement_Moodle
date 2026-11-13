# Módulo compute: EC2 com Docker que sobe o Moodle no boot.

# TODO: data "aws_ami" para a Amazon Linux 2023 mais recente
# TODO: data "aws_iam_instance_profile" para o LabRole (o Learn Lab não permite criar IAM)
# TODO: aws_key_pair com var.ec2_public_key
# TODO: aws_instance na var.public_subnet_id com user_data = templatefile("${path.module}/user_data.sh", {...})
#       passando rds_endpoint, db_name, db_username e db_password
