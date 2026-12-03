# Implementation Plan: Módulo Terraform `networking`

## Overview

Implementar os recursos de rede do Moodle na AWS dentro de `terraform/modules/networking/`. As tarefas seguem uma ordem incremental: cada passo produz código que se integra ao anterior, sem código órfão. A implementação abrange três arquivos: `variables.tf`, `main.tf` e `outputs.tf`.

## Tasks

- [x] 1. Atualizar `variables.tf` — adicionar `default` e `validation` em `ssh_allowed_cidr`
  - Adicionar `default = ""` à variável `ssh_allowed_cidr` para torná-la opcional.
  - Adicionar bloco `validation` que aceita só vazio ou um IPv4 `/32` válido (`can(cidrnetmask(...)) && endswith(..., "/32")`), recusando qualquer `/0`.
  - Manter as variáveis `project_name` e `vpc_cidr` sem alteração.
  - _Cobre: Req 8.3_

- [x] 2. Implementar VPC e data source de AZs em `main.tf`
  - Declarar `data "aws_availability_zones" "available"` com `state = "available"` para obter as AZs dinâmicas.
  - Criar `aws_vpc.main` com `cidr_block = var.vpc_cidr`, `enable_dns_support = true`, `enable_dns_hostnames = true` e tag `Name = "moodle-challenge-vpc"`.
  - _Cobre: Req 1.1, 1.2, 1.3, 1.4, 2.3, 3.3_

- [x] 3. Implementar subnets públicas e privadas em `main.tf`
  - Criar `aws_subnet.public_a` (CIDR `cidrsubnet(var.vpc_cidr, 8, 1)` = `10.0.1.0/24`, AZ `names[0]`, `map_public_ip_on_launch = true`, tag `moodle-challenge-public-a`).
  - Criar `aws_subnet.public_b` (CIDR `cidrsubnet(var.vpc_cidr, 8, 2)` = `10.0.2.0/24`, AZ `names[1]`, `map_public_ip_on_launch = true`, tag `moodle-challenge-public-b`).
  - Criar `aws_subnet.private_a` (CIDR `cidrsubnet(var.vpc_cidr, 8, 101)` = `10.0.101.0/24`, AZ `names[0]`, `map_public_ip_on_launch` omitido/`false`, tag `moodle-challenge-private-a`).
  - Criar `aws_subnet.private_b` (CIDR `cidrsubnet(var.vpc_cidr, 8, 102)` = `10.0.102.0/24`, AZ `names[1]`, `map_public_ip_on_launch` omitido/`false`, tag `moodle-challenge-private-b`).
  - _Cobre: Req 2.1, 2.2, 2.3, 2.4, 2.5, 3.1, 3.2, 3.3, 3.4, 3.5_

- [x] 4. Implementar Internet Gateway, route tables e associações em `main.tf`
  - Criar `aws_internet_gateway.main` com `vpc_id = aws_vpc.main.id` e tag `moodle-challenge-igw`.
  - Criar `aws_route_table.public` com rota `0.0.0.0/0 → aws_internet_gateway.main.id` e tag `moodle-challenge-rt-public`.
  - Criar dois `aws_route_table_association` ligando `aws_route_table.public` às subnets `public_a` e `public_b`.
  - Criar `aws_route_table.private` **sem bloco `route` explícito** (apenas rota local automática da AWS) e tag `moodle-challenge-rt-private`.
  - Criar dois `aws_route_table_association` ligando `aws_route_table.private` às subnets `private_a` e `private_b`.
  - _Cobre: Req 4.1, 4.2, 5.1, 5.2, 5.3, 6.1, 6.2, 6.3, 6.4_

- [x] 5. Implementar Security Group da aplicação (`sg-app`) com HTTP e egress em `main.tf`
  - Criar `aws_security_group.sg_app` com `name = "moodle-challenge-sg-app"`, `vpc_id = aws_vpc.main.id` e tag `Name`.
  - Adicionar bloco `ingress` para TCP/80 originado de `0.0.0.0/0`.
  - Adicionar bloco `egress` permitindo todo o tráfego de saída (protocolo `-1`, porta `0`, destino `0.0.0.0/0`).
  - _Cobre: Req 7.1, 7.2, 7.3_

- [x] 6. Implementar regra SSH condicional no `sg-app` via bloco `dynamic` em `main.tf`
  - Adicionar bloco `dynamic "ingress"` ao recurso `aws_security_group.sg_app` já criado na tarefa anterior.
  - O `for_each` deve avaliar: `var.ssh_allowed_cidr != "" ? [var.ssh_allowed_cidr] : []`.
  - O bloco `content` deve configurar `from_port = 22`, `to_port = 22`, `protocol = "tcp"`, `cidr_blocks = [ingress.value]` e `description = "SSH administrativo"`.
  - Conferir no plan da raiz (E6) que, com `ssh_allowed_cidr = ""`, nenhuma regra SSH aparece.
  - _Cobre: Req 8.1, 8.2_

- [x] 7. Implementar Security Group do banco de dados (`sg-db`) em `main.tf`
  - Criar `aws_security_group.sg_db` com `name = "moodle-challenge-sg-db"`, `vpc_id = aws_vpc.main.id` e tag `Name`.
  - Adicionar bloco `ingress` para TCP/5432 com `security_groups = [aws_security_group.sg_app.id]` (sem `cidr_blocks`).
  - Declarar `egress = []` (attribute-as-blocks), com comentário explicando que garante zero egress também contra drift.
  - _Cobre: Req 9.1, 9.2, 9.3, 10.1_

- [x] 8. Implementar outputs em `outputs.tf`, validar e formatar
  - Preencher `outputs.tf` com os cinco outputs (um sexto, `availability_zones`, foi acrescentado na E4 — ver ajuste manual nº 11): `vpc_id`, `public_subnet_ids` (lista com dois elementos), `private_subnet_ids` (lista com dois elementos), `ec2_security_group_id` e `rds_security_group_id`.
  - Adicionar `description` descritiva em cada output.
  - Descomentar o bloco `module "networking"` em `terraform/main.tf`, para o módulo aparecer no plan da raiz.
  - Em `terraform/modules/networking/`: `terraform init -backend=false && terraform validate`; na raiz do repositório: `terraform fmt -check -recursive terraform/`.
  - _Cobre: Req 11.1, 11.2, 11.3, 11.4, 11.5, 11.6_

## Notes

- Todas as alterações ficam exclusivamente dentro de `terraform/modules/networking/` (`variables.tf`, `main.tf`, `outputs.tf`).
- A ordem das tarefas é obrigatória: cada recurso referencia recursos criados em tarefas anteriores.
- Nenhuma tarefa usa recurso `aws_iam_*`, atendendo à restrição do Learner Lab (Req 10.1).
- Tarefas ajustadas manualmente após o parecer V02 (ver "Ajustes manuais" no `design.md`).
- A tarefa 8 inclui a validação formal (`terraform validate`) e formatação canônica (`terraform fmt`) como etapa explícita antes de considerar o módulo pronto.

## Task Dependency Graph

```json
{
  "waves": [
    { "id": 0, "tasks": ["1"] },
    { "id": 1, "tasks": ["2"] },
    { "id": 2, "tasks": ["3"] },
    { "id": 3, "tasks": ["4"] },
    { "id": 4, "tasks": ["5"] },
    { "id": 5, "tasks": ["6"] },
    { "id": 6, "tasks": ["7"] },
    { "id": 7, "tasks": ["8"] }
  ]
}
```
