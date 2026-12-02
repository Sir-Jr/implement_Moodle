# Requirements Document

## Introduction

Este documento especifica os requisitos funcionais e de restrição para o módulo Terraform `networking`, responsável por provisionar a infraestrutura de rede da aplicação Moodle na AWS (`us-east-1`), dentro de um ambiente Learner Lab universitário (AWS Academy com restrições IAM). O módulo abrange VPC, subnets, Internet Gateway, tabelas de roteamento e security groups para as camadas de aplicação (EC2) e banco de dados (RDS).

## Glossary

- **Networking_Module**: módulo Terraform localizado em `terraform/modules/networking/`, responsável por todos os recursos de rede descritos neste documento.
- **VPC**: Virtual Private Cloud AWS — rede virtual isolada onde todos os recursos do projeto são alocados.
- **Subnet_Pública**: subnet cuja tabela de roteamento possui rota de saída para a Internet via Internet Gateway e que atribui IP público automaticamente às instâncias.
- **Subnet_Privada**: subnet sem rota de saída para a Internet e sem atribuição automática de IP público.
- **Internet_Gateway**: recurso AWS que habilita comunicação bidirecional entre a VPC e a Internet.
- **Route_Table_Pública**: tabela de roteamento associada às subnets públicas, contendo a rota `0.0.0.0/0 → Internet_Gateway`.
- **Route_Table_Privada**: tabela de roteamento associada às subnets privadas, contendo apenas a rota local da VPC.
- **SG_App**: security group `moodle-challenge-sg-app`, associado à instância EC2 que hospeda o Moodle.
- **SG_DB**: security group `moodle-challenge-sg-db`, associado à instância RDS PostgreSQL.
- **Data_Source_AZs**: data source Terraform `aws_availability_zones` utilizado para obter dinamicamente as zonas de disponibilidade ativas na região.
- **ssh_allowed_cidr**: variável de entrada do módulo que define o bloco CIDR autorizado para acesso SSH à EC2; quando vazia (`""`), nenhuma regra SSH é criada.
- **Learner_Lab**: conta AWS Academy com restrições IAM que proíbem a criação de recursos `aws_iam_*` e tornam NAT Gateway economicamente inviável.

## Requirements

### Requirement 1: VPC Principal

**User Story:** Como engenheiro de infraestrutura, quero provisionar uma VPC com suporte a DNS habilitado, para que os recursos internos se resolvam por hostname, o Moodle consiga estabelecer conexões com o RDS pelo nome DNS gerado pela AWS e a EC2 receba DNS público, usado como URL do Moodle (o Route 53 não está disponível no Learner Lab).

#### Acceptance Criteria

1. THE Networking_Module SHALL criar um recurso `aws_vpc` com nome `moodle-challenge-vpc`.
2. THE Networking_Module SHALL configurar o bloco CIDR da VPC como `10.0.0.0/16`.
3. THE Networking_Module SHALL habilitar `enable_dns_support = true` na VPC.
4. THE Networking_Module SHALL habilitar `enable_dns_hostnames = true` na VPC.

### Requirement 2: Subnets Públicas

**User Story:** Como engenheiro de infraestrutura, quero duas subnets públicas em zonas de disponibilidade distintas, para que a instância EC2 receba um IP público automaticamente e a arquitetura possa suportar expansão futura com ALB ou ASG.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar duas subnets públicas com os CIDRs `10.0.1.0/24` e `10.0.2.0/24` respectivamente.
2. THE Networking_Module SHALL atribuir nomes `moodle-challenge-public-a` e `moodle-challenge-public-b` a essas subnets.
3. THE Networking_Module SHALL alocar cada subnet pública em uma zona de disponibilidade distinta, obtida dinamicamente via Data_Source_AZs (primeira e segunda AZs disponíveis em `us-east-1`).
4. THE Networking_Module SHALL configurar `map_public_ip_on_launch = true` em ambas as subnets públicas.
5. FOR ALL pares de subnets públicas, THE Networking_Module SHALL garantir que os blocos CIDR são distintos entre si e estão inteiramente contidos no bloco CIDR da VPC (`10.0.0.0/16`).

### Requirement 3: Subnets Privadas

**User Story:** Como engenheiro de infraestrutura, quero duas subnets privadas em zonas de disponibilidade distintas, para que o RDS seja isolado da Internet e o DB Subnet Group atenda ao requisito de múltiplas AZs da AWS.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar duas subnets privadas com os CIDRs `10.0.101.0/24` e `10.0.102.0/24` respectivamente.
2. THE Networking_Module SHALL atribuir nomes `moodle-challenge-private-a` e `moodle-challenge-private-b` a essas subnets.
3. THE Networking_Module SHALL alocar cada subnet privada em uma zona de disponibilidade distinta, obtida dinamicamente via Data_Source_AZs (primeira e segunda AZs disponíveis em `us-east-1`).
4. THE Networking_Module SHALL configurar `map_public_ip_on_launch = false` (padrão) em ambas as subnets privadas.
5. FOR ALL pares de subnets privadas, THE Networking_Module SHALL garantir que os blocos CIDR são distintos entre si, distintos dos blocos das subnets públicas e estão inteiramente contidos no bloco CIDR da VPC (`10.0.0.0/16`).

### Requirement 4: Internet Gateway

**User Story:** Como engenheiro de infraestrutura, quero um Internet Gateway anexado à VPC, para que as subnets públicas tenham conectividade bidirecional com a Internet.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar um recurso `aws_internet_gateway` com nome `moodle-challenge-igw`.
2. THE Networking_Module SHALL anexar o Internet_Gateway à VPC criada no Requirement 1.

### Requirement 5: Tabela de Roteamento Pública

**User Story:** Como engenheiro de infraestrutura, quero uma tabela de roteamento com rota para a Internet associada às subnets públicas, para que a EC2 e quaisquer futuros recursos públicos tenham saída para a Internet.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar uma Route_Table_Pública associada à VPC.
2. THE Networking_Module SHALL adicionar uma rota `0.0.0.0/0` apontando para o Internet_Gateway na Route_Table_Pública.
3. THE Networking_Module SHALL criar associações entre a Route_Table_Pública e cada uma das duas subnets públicas (`moodle-challenge-public-a` e `moodle-challenge-public-b`).

### Requirement 6: Tabela de Roteamento Privada

**User Story:** Como engenheiro de infraestrutura, quero uma tabela de roteamento sem rota de saída para a Internet associada às subnets privadas, para que o RDS fique isolado da Internet sem custo de NAT Gateway.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar uma Route_Table_Privada associada à VPC, contendo apenas a rota local (`10.0.0.0/16`).
2. THE Networking_Module SHALL criar associações entre a Route_Table_Privada e cada uma das duas subnets privadas (`moodle-challenge-private-a` e `moodle-challenge-private-b`).
3. THE Networking_Module SHALL garantir que a Route_Table_Privada não contém nenhuma rota com destino `0.0.0.0/0`.
4. THE Networking_Module SHALL garantir que a Route_Table_Privada não referencia nenhum NAT Gateway nem Internet Gateway.

### Requirement 7: Security Group da Aplicação (SG_App)

**User Story:** Como engenheiro de infraestrutura, quero um security group para a EC2 que permita tráfego HTTP público e saída irrestrita, para que o Moodle seja acessível na porta 80 e consiga se comunicar com serviços externos e com o RDS.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar um recurso `aws_security_group` com nome `moodle-challenge-sg-app` (referenciado como SG_App).
2. THE Networking_Module SHALL adicionar uma regra de ingress ao SG_App permitindo TCP na porta 80 originado de `0.0.0.0/0`.
3. THE Networking_Module SHALL adicionar uma regra de egress ao SG_App permitindo todo o tráfego de saída (`0.0.0.0/0`, todos os protocolos e portas).

### Requirement 8: Regra SSH Condicional no SG_App

**User Story:** Como engenheiro de infraestrutura, quero que a regra SSH da porta 22 seja criada apenas quando um CIDR específico for informado, e que o CIDR `0.0.0.0/0` seja rejeitado na variável, para que o acesso administrativo via SSH não fique exposto publicamente por engano.

#### Acceptance Criteria

1. WHEN `ssh_allowed_cidr` for uma string não vazia, THE Networking_Module SHALL adicionar uma regra de ingress ao SG_App permitindo TCP na porta 22 originado do CIDR definido em `ssh_allowed_cidr`.
2. IF `ssh_allowed_cidr` for uma string vazia (`""`), THEN THE Networking_Module SHALL não criar nenhuma regra de ingress na porta 22 no SG_App.
3. IF `ssh_allowed_cidr` não for vazio nem um bloco IPv4 `/32` válido, THEN THE Networking_Module SHALL rejeitar o valor no `terraform plan`, com uma mensagem de erro de validação, antes de qualquer chamada à API da AWS.

### Requirement 9: Security Group do Banco de Dados (SG_DB)

**User Story:** Como engenheiro de infraestrutura, quero um security group para o RDS que permita acesso PostgreSQL exclusivamente a partir da EC2, para que o banco de dados não seja acessível por nenhum outro recurso ou origem externa.

#### Acceptance Criteria

1. THE Networking_Module SHALL criar um recurso `aws_security_group` com nome `moodle-challenge-sg-db` (referenciado como SG_DB).
2. THE Networking_Module SHALL adicionar uma regra de ingress ao SG_DB permitindo TCP na porta 5432 cuja origem é o identificador do SG_App (referência de security group, não bloco CIDR).
3. THE Networking_Module SHALL garantir que o SG_DB não possui nenhuma regra de egress, declarando `egress = []`: a regra de egress padrão que a AWS cria em todo security group novo é removida pelo Terraform, e a declaração explícita mantém zero regras também contra alterações feitas fora do Terraform.

### Requirement 10: Restrição do Learner Lab — Sem Recursos IAM

**User Story:** Como estudante operando em uma conta AWS Academy (Learner Lab), preciso que o módulo não declare recursos IAM, para que o provisionamento não falhe por falta de permissões e a conta permaneça dentro das políticas do laboratório.

#### Acceptance Criteria

1. THE Networking_Module SHALL não declarar nenhum recurso do tipo `aws_iam_*` em nenhum arquivo `.tf` pertencente ao módulo.

### Requirement 11: Outputs Obrigatórios do Módulo

**User Story:** Como engenheiro de infraestrutura, quero que o módulo exporte os identificadores dos recursos de rede criados, para que outros módulos Terraform (como `compute` e `database`) possam referenciar a VPC, as subnets e os security groups sem acoplamento direto.

#### Acceptance Criteria

1. THE Networking_Module SHALL exportar o output `vpc_id` contendo o ID da VPC criada.
2. THE Networking_Module SHALL exportar o output `public_subnet_ids` contendo a lista de IDs das duas subnets públicas.
3. THE Networking_Module SHALL exportar o output `private_subnet_ids` contendo a lista de IDs das duas subnets privadas.
4. THE Networking_Module SHALL exportar o output `ec2_security_group_id` contendo o ID do SG_App.
5. THE Networking_Module SHALL exportar o output `rds_security_group_id` contendo o ID do SG_DB.
6. THE Networking_Module SHALL garantir que `public_subnet_ids` contém exatamente dois elementos e que `private_subnet_ids` contém exatamente dois elementos.
