# Design Document — Módulo Terraform `networking`

## Overview

O módulo `networking` provisiona toda a camada de rede necessária para hospedar o Moodle na AWS (`us-east-1`) dentro de um ambiente Learner Lab universitário (AWS Academy com restrições IAM). Ele entrega:

- Uma **VPC** isolada com suporte completo a DNS.
- Duas **subnets públicas** (para a EC2) e duas **subnets privadas** (para o RDS), cada par em zonas de disponibilidade distintas.
- Um **Internet Gateway** e tabelas de roteamento separadas para tráfego público e privado.
- Dois **security groups** — um para a aplicação (`SG_App`) e outro para o banco de dados (`SG_DB`) — com regras de acesso mínimas.
- Uma **regra SSH condicional** que só existe quando um CIDR específico e não-irrestrito é fornecido.

**Restrição central do ambiente:** O Learner Lab proíbe recursos `aws_iam_*` e torna NAT Gateways economicamente inviáveis. O design não usa nenhum dos dois.

**Nota sobre Property-Based Testing:** Este módulo é Terraform — configuração IaC declarativa, não código com lógica de transformação. Conforme as diretrizes deste workflow, PBT não se aplica a IaC. A seção de Correctness Properties documenta invariantes lógicos verificados por inspeção estática, `terraform validate`/`terraform plan` e policy checks (Conftest/OPA), que são as ferramentas corretas para este domínio.

---

## Architecture

### Diagrama de Arquitetura

```
┌──────────────────────── AWS us-east-1 ────────────────────────────────────────┐
│                                                                               │
│   VPC: moodle-challenge-vpc  (10.0.0.0/16)                                   │
│   ├─ enable_dns_support    = true                                             │
│   └─ enable_dns_hostnames  = true                                             │
│                                                                               │
│   ┌─── Internet ──────────────────────────────────────────────────────────┐   │
│   │                 ▲  ▼                                                  │   │
│   │       aws_internet_gateway  (moodle-challenge-igw)                   │   │
│   └───────────────────────────────────────────────────────────────────────┘   │
│                          │                                                    │
│          ┌───────────────┴──────────────────────┐                            │
│          │   Route Table Pública                 │                            │
│          │   moodle-challenge-rt-public           │                            │
│          │   0.0.0.0/0 → igw                     │                            │
│          └──────────┬──────────────┬─────────────┘                            │
│                     │              │                                           │
│          ┌──────────▼──┐  ┌────────▼────────┐                                │
│          │ Subnet Pub A│  │  Subnet Pub B   │                                │
│          │10.0.1.0/24  │  │  10.0.2.0/24   │   map_public_ip_on_launch=true  │
│          │  AZ[0]      │  │    AZ[1]        │                                │
│          │ EC2 (sg-app)│  │   (reserva)     │                                │
│          └─────────────┘  └────────────────┘                                │
│                                                                               │
│          ┌──────────────────────────────────────┐                            │
│          │   Route Table Privada                 │                            │
│          │   moodle-challenge-rt-private          │                            │
│          │   (apenas rota local 10.0.0.0/16)     │                            │
│          └──────────┬──────────────┬─────────────┘                            │
│                     │              │                                           │
│          ┌──────────▼──┐  ┌────────▼────────┐                                │
│          │Subnet Priv A│  │  Subnet Priv B  │                                │
│          │10.0.101.0/24│  │  10.0.102.0/24  │   map_public_ip_on_launch=false │
│          │  AZ[0]      │  │    AZ[1]         │                                │
│          │ RDS (sg-db) │  │   (sem RDS)      │                                │
│          └─────────────┘  └────────────────┘                                │
│                                                                               │
│   ┌───── SG_App: moodle-challenge-sg-app ────────────────────────────────┐   │
│   │  Ingress: TCP 80  ← 0.0.0.0/0                                       │   │
│   │  Ingress: TCP 22  ← var.ssh_allowed_cidr  (somente se não vazio)    │   │
│   │  Egress:  ALL     → 0.0.0.0/0                                       │   │
│   └──────────────────────────────────────────────────────────────────────┘   │
│                                                                               │
│   ┌───── SG_DB: moodle-challenge-sg-db ─────────────────────────────────┐   │
│   │  Ingress: TCP 5432 ← security_group_id = SG_App.id                  │   │
│   │  Egress:  nenhuma — egress = [] (padrão da AWS removido)             │   │
│   └──────────────────────────────────────────────────────────────────────┘   │
│                                                                               │
└───────────────────────────────────────────────────────────────────────────────┘
```

---

## Components and Interfaces

### 1. Data Source — `aws_availability_zones`

**Decisão de design:** Em vez de fixar `us-east-1a` e `us-east-1b` nos arquivos `.tf`, o módulo usa `data "aws_availability_zones"` para obter dinamicamente as AZs ativas na conta. Isso evita falhas caso uma AZ esteja temporariamente indisponível no Learner Lab e permite portabilidade para outras regiões sem alterar o código.

```hcl
data "aws_availability_zones" "available" {
  state = "available"
}
```

As subnets referenciam as AZs pelos índices:
- `data.aws_availability_zones.available.names[0]` → primeira AZ disponível
- `data.aws_availability_zones.available.names[1]` → segunda AZ disponível

**Mapeia:** Req 2.3, Req 3.3

---

### 2. VPC — `aws_vpc.main`

| Argumento              | Valor                    |
|------------------------|--------------------------|
| `cidr_block`           | `var.vpc_cidr` (`10.0.0.0/16`) |
| `enable_dns_support`   | `true`                   |
| `enable_dns_hostnames` | `true`                   |
| `tags.Name`            | `moodle-challenge-vpc`   |

Ambos os atributos DNS são necessários para que a AWS gere nomes DNS para instâncias EC2 e endpoints RDS, permitindo que o Moodle conecte ao banco pelo hostname em vez do IP, e para que a EC2 receba DNS público, usado como URL do Moodle (o Route 53 não está disponível no Learner Lab).

**Nomes:** todo `tags.Name` é formado como `"${var.project_name}-<sufixo>"`; com o valor padrão `moodle-challenge`, resultam exatamente nos nomes das tabelas deste documento.

**Mapeia:** Req 1.1, 1.2, 1.3, 1.4

---

### 3. Subnets Públicas — `aws_subnet.public_a` e `aws_subnet.public_b`

| Argumento                    | `public_a`                              | `public_b`                              |
|------------------------------|-----------------------------------------|-----------------------------------------|
| `vpc_id`                     | `aws_vpc.main.id`                       | `aws_vpc.main.id`                       |
| `cidr_block`                 | `cidrsubnet(var.vpc_cidr, 8, 1)` = `10.0.1.0/24` | `cidrsubnet(var.vpc_cidr, 8, 2)` = `10.0.2.0/24` |
| `availability_zone`          | `names[0]`                              | `names[1]`                              |
| `map_public_ip_on_launch`    | `true`                                  | `true`                                  |
| `tags.Name`                  | `moodle-challenge-public-a`             | `moodle-challenge-public-b`             |

**Mapeia:** Req 2.1, 2.2, 2.3, 2.4, 2.5

---

### 4. Subnets Privadas — `aws_subnet.private_a` e `aws_subnet.private_b`

| Argumento                    | `private_a`                             | `private_b`                             |
|------------------------------|-----------------------------------------|-----------------------------------------|
| `vpc_id`                     | `aws_vpc.main.id`                       | `aws_vpc.main.id`                       |
| `cidr_block`                 | `cidrsubnet(var.vpc_cidr, 8, 101)` = `10.0.101.0/24` | `cidrsubnet(var.vpc_cidr, 8, 102)` = `10.0.102.0/24` |
| `availability_zone`          | `names[0]`                              | `names[1]`                              |
| `map_public_ip_on_launch`    | `false` (padrão)                        | `false` (padrão)                        |
| `tags.Name`                  | `moodle-challenge-private-a`            | `moodle-challenge-private-b`            |

Os CIDRs `10.0.101.x` foram escolhidos deliberadamente longe dos CIDRs públicos `10.0.1.x` e `10.0.2.x`, garantindo separação visual e evitando sobreposição acidental em expansões futuras.

**Mapeia:** Req 3.1, 3.2, 3.3, 3.4, 3.5

---

### 5. Internet Gateway — `aws_internet_gateway.main`

| Argumento   | Valor                      |
|-------------|----------------------------|
| `vpc_id`    | `aws_vpc.main.id`          |
| `tags.Name` | `moodle-challenge-igw`     |

O IGW deve ser declarado antes das route tables que o referenciam; o Terraform resolve a dependência automaticamente via referência implícita.

**Mapeia:** Req 4.1, 4.2

---

### 6. Route Table Pública — `aws_route_table.public`

| Argumento   | Valor                          |
|-------------|--------------------------------|
| `vpc_id`    | `aws_vpc.main.id`              |
| `tags.Name` | `moodle-challenge-rt-public`   |

Rota declarada dentro do bloco `route`:

| `cidr_block`  | `gateway_id`                      |
|---------------|-----------------------------------|
| `0.0.0.0/0`   | `aws_internet_gateway.main.id`    |

Associações (`aws_route_table_association`):
- `public_a`: `subnet_id = aws_subnet.public_a.id`
- `public_b`: `subnet_id = aws_subnet.public_b.id`

**Mapeia:** Req 5.1, 5.2, 5.3

---

### 7. Route Table Privada — `aws_route_table.private`

| Argumento   | Valor                          |
|-------------|--------------------------------|
| `vpc_id`    | `aws_vpc.main.id`              |
| `tags.Name` | `moodle-challenge-rt-private`  |

**Sem bloco `route` explícito.** A AWS insere automaticamente a rota local `10.0.0.0/16 → local` para toda route table. Nenhuma rota adicional é declarada, garantindo isolamento total das subnets privadas.

**Decisão:** Não usar NAT Gateway (custo) nem Internet Gateway nesta route table. O RDS não precisa de acesso à Internet; a ausência de rota de saída é intencional e alinhada com a restrição do Learner Lab.

Associações (`aws_route_table_association`):
- `private_a`: `subnet_id = aws_subnet.private_a.id`
- `private_b`: `subnet_id = aws_subnet.private_b.id`

**Mapeia:** Req 6.1, 6.2, 6.3, 6.4

---

### 8. Security Group da Aplicação — `aws_security_group.sg_app`

| Argumento   | Valor                          |
|-------------|--------------------------------|
| `name`      | `moodle-challenge-sg-app`      |
| `vpc_id`    | `aws_vpc.main.id`              |
| `tags.Name` | `moodle-challenge-sg-app`      |

**Regras de ingress fixas:**

| Protocolo | Porta | Origem        | Descrição                      |
|-----------|-------|---------------|--------------------------------|
| `tcp`     | `80`  | `0.0.0.0/0`   | Tráfego HTTP público ao Moodle |

**Regra SSH condicional** (ver seção abaixo).

**Regra de egress:**

| Protocolo | Porta | Destino       |
|-----------|-------|---------------|
| `-1` (all)| `0`   | `0.0.0.0/0`   |

**Mapeia:** Req 7.1, 7.2, 7.3

---

### 9. Lógica Condicional da Regra SSH

**Decisão de design:** A regra SSH não deve existir quando `ssh_allowed_cidr` está vazio, pois a ausência de um bloco de firewall é mais segura do que uma regra negando tudo. A abordagem adotada é um bloco `dynamic`:

```hcl
dynamic "ingress" {
  for_each = var.ssh_allowed_cidr != "" ? [var.ssh_allowed_cidr] : []
  content {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [ingress.value]
    description = "SSH administrativo"
  }
}
```

O `for_each` recebe uma lista de um elemento quando o CIDR está preenchido e uma lista vazia quando não está. Isso é idiomático em Terraform e evita o uso de `count` em recursos separados, que geraria recursos com índices numéricos no estado.

**Validação da variável `ssh_allowed_cidr`:**

```hcl
variable "ssh_allowed_cidr" {
  description = "IP autorizado na porta 22 do SG_App, no formato /32. Vazio = sem regra SSH."
  type        = string
  default     = ""
  validation {
    condition = var.ssh_allowed_cidr == "" || (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      endswith(var.ssh_allowed_cidr, "/32")
    )
    error_message = "ssh_allowed_cidr deve ser vazio ou um único IPv4 no formato /32 (ex.: 203.0.113.10/32)."
  }
}
```

A função `can(cidrnetmask(...))` verifica que a string é um CIDR IPv4 sintaticamente válido, e `endswith(..., "/32")`
exige um único endereço — o contrato da arquitetura diz "o seu IP /32". Isso recusa qualquer `/0` (`0.0.0.0/0`,
`10.0.0.0/0`, `1.2.3.4/0`) e faixas largas como `0.0.0.0/1`, que a versão anterior desta validação aceitava.
A `validation` de variável é avaliada no **`terraform plan`** (com o valor real vindo da raiz), não no
`terraform validate`.

**Comportamento esperado:**

| `ssh_allowed_cidr`     | Resultado                                     |
|------------------------|-----------------------------------------------|
| `""`                   | Nenhuma regra SSH criada                      |
| `"203.0.113.10/32"`    | Regra TCP/22 criada para esse CIDR            |
| `"0.0.0.0/0"`          | `terraform plan` falha com mensagem clara     |
| `"10.0.0.0/0"`         | `terraform plan` falha (não é `/32`)          |
| `"not-a-cidr"`         | `terraform plan` falha via `can()`            |

**Mapeia:** Req 8.1, 8.2, 8.3

---

### 10. Security Group do Banco de Dados — `aws_security_group.sg_db`

| Argumento              | Valor                          |
|------------------------|--------------------------------|
| `name`                 | `moodle-challenge-sg-db`       |
| `vpc_id`               | `aws_vpc.main.id`              |
| `tags.Name`            | `moodle-challenge-sg-db`       |

**Regra de ingress:**

| Protocolo | Porta  | Origem (security group)      | Descrição                        |
|-----------|--------|------------------------------|----------------------------------|
| `tcp`     | `5432` | `aws_security_group.sg_app.id` | PostgreSQL exclusivo da EC2    |

A regra usa `security_groups = [aws_security_group.sg_app.id]` em vez de um bloco CIDR. Isso garante que somente a EC2 que usa o `SG_App` pode conectar ao RDS, independentemente de qual IP privado ela tenha recebido — eliminando a necessidade de gerenciar CIDRs das subnets públicas manualmente.

**Por que o SG_DB não tem regra de egress:**

A AWS cria uma regra de egress "ALLOW ALL" em todo security group novo numa VPC; o provider `aws` remove essa regra ao
criar o SG. Para o RDS, tráfego de saída é desnecessário: o banco só responde a conexões. Para manter **zero egress
também contra alterações feitas fora do Terraform** (drift), o recurso declara explicitamente `egress = []`: em modo
attribute-as-blocks, a lista vazia faz o Terraform gerenciar o egress e remover qualquer regra que apareça. Apenas
omitir o bloco `egress` deixaria o egress fora do controle do Terraform depois da criação.

**Mapeia:** Req 9.1, 9.2, 9.3

---

### 11. Outputs do Módulo

```hcl
output "vpc_id" {
  description = "ID da VPC criada pelo módulo networking."
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Lista com os IDs das duas subnets públicas (AZ[0] e AZ[1])."
  value       = [aws_subnet.public_a.id, aws_subnet.public_b.id]
}

output "private_subnet_ids" {
  description = "Lista com os IDs das duas subnets privadas (AZ[0] e AZ[1])."
  value       = [aws_subnet.private_a.id, aws_subnet.private_b.id]
}

output "ec2_security_group_id" {
  description = "ID do security group da aplicação (SG_App)."
  value       = aws_security_group.sg_app.id
}

output "rds_security_group_id" {
  description = "ID do security group do banco de dados (SG_DB)."
  value       = aws_security_group.sg_db.id
}
```

As listas `public_subnet_ids` e `private_subnet_ids` são construídas literalmente com dois elementos cada, garantindo por construção que sempre têm cardinalidade 2.

**Mapeia:** Req 11.1, 11.2, 11.3, 11.4, 11.5, 11.6

---

## Data Models

### Variáveis de entrada do módulo

| Variável          | Tipo     | Padrão  | Obrigatório | Descrição                                                       |
|-------------------|----------|---------|-------------|-----------------------------------------------------------------|
| `project_name`    | `string` | —       | Sim         | Prefixo usado nos nomes e tags dos recursos AWS.               |
| `vpc_cidr`        | `string` | —       | Sim         | Bloco CIDR da VPC (ex.: `10.0.0.0/16`).                        |
| `ssh_allowed_cidr`| `string` | `""`    | Não         | CIDR autorizado na porta 22. Vazio = sem regra SSH. Validado. |

### Outputs exportados

| Output                  | Tipo           | Consumidores esperados               |
|-------------------------|----------------|---------------------------------------|
| `vpc_id`                | `string`       | Módulos `compute` e `database`        |
| `public_subnet_ids`     | `list(string)` | Módulo `compute` (EC2, futuros ALBs)  |
| `private_subnet_ids`    | `list(string)` | Módulo `database` (DB Subnet Group)   |
| `ec2_security_group_id` | `string`       | Módulo `compute`                      |
| `rds_security_group_id` | `string`       | Módulo `database`                     |

### Mapa de CIDRs

```
10.0.0.0/16        ← VPC
├─ 10.0.1.0/24     ← public_a  (AZ[0])
├─ 10.0.2.0/24     ← public_b  (AZ[1])
├─ 10.0.101.0/24   ← private_a (AZ[0])
└─ 10.0.102.0/24   ← private_b (AZ[1])
```

Verificação de contenção e disjunção:
- `10.0.1.0/24` ⊂ `10.0.0.0/16` ✓ (host range: 10.0.1.0–10.0.1.255)
- `10.0.2.0/24` ⊂ `10.0.0.0/16` ✓ (host range: 10.0.2.0–10.0.2.255)
- `10.0.101.0/24` ⊂ `10.0.0.0/16` ✓ (host range: 10.0.101.0–10.0.101.255)
- `10.0.102.0/24` ⊂ `10.0.0.0/16` ✓ (host range: 10.0.102.0–10.0.102.255)
- Os quatro blocos são disjuntos entre si ✓

---

## Correctness Properties

> **Nota sobre a abordagem:** Este módulo é Terraform — configuração IaC declarativa. Property-based testing (PBT) não se aplica aqui, pois não há funções com espaço de entrada variável para testar com geradores aleatórios. As propriedades abaixo são **invariantes lógicos** verificados por inspeção estática do código, `terraform validate`, `terraform plan` e revisão do plano (parecer da revisão). Elas documentam o que o módulo deve garantir em qualquer execução correta.

---

### Property 1: Contenção dos CIDRs das subnets na VPC

Para qualquer execução do módulo com `vpc_cidr = "10.0.0.0/16"`, todos os quatro blocos CIDR de subnet (`10.0.1.0/24`, `10.0.2.0/24`, `10.0.101.0/24`, `10.0.102.0/24`) estão estritamente contidos no bloco CIDR da VPC e são disjuntos entre si.

**Validates: Requirements 2.5, 3.5**

---

### Property 2: Disjunção entre subnets públicas e privadas

Para qualquer configuração válida do módulo, nenhum bloco CIDR de subnet pública se sobrepõe a nenhum bloco CIDR de subnet privada.

**Validates: Requirements 3.5**

---

### Property 3: Ausência de rota Internet na tabela privada

Para qualquer execução do módulo, a Route_Table_Privada não contém nenhuma rota com destino `0.0.0.0/0` e não referencia nenhum Internet Gateway nem NAT Gateway.

**Validates: Requirements 6.3, 6.4**

---

### Property 4: Isolamento de acesso ao banco de dados

Para qualquer execução do módulo, o SG_DB não admite conexões na porta 5432 provenientes de nenhum bloco CIDR — apenas do identificador de security group do SG_App.

**Validates: Requirements 9.2, 9.3**

---

### Property 5: Comportamento da regra SSH

Para qualquer valor de `ssh_allowed_cidr`:
- Se `ssh_allowed_cidr == ""`, então nenhuma regra de ingress na porta 22 é criada no SG_App.
- Se `ssh_allowed_cidr` é um IPv4 `/32` válido, então exatamente uma regra de ingress na porta 22 é criada com esse CIDR como origem.
- Se `ssh_allowed_cidr` não é vazio nem um `/32` válido (inclui qualquer `/0`), então o `terraform plan` falha e nenhum recurso é criado.

**Validates: Requirements 8.1, 8.2, 8.3**

---

### Property 6: Ausência de recursos IAM

Para qualquer arquivo `.tf` pertencente ao módulo `networking`, não existe nenhum recurso do tipo `aws_iam_*`.

**Validates: Requirements 10.1**

---

## Error Handling

### Valor inválido de `ssh_allowed_cidr`

A validação da variável `ssh_allowed_cidr` ocorre no `terraform plan` (na variável da raiz e na do módulo); o plan falha e nenhum recurso é criado. A mensagem de erro explícita guia o operador:

```
Error: Invalid value for variable
  on variables.tf line N, in variable "ssh_allowed_cidr":
  │   N: variable "ssh_allowed_cidr" {
  │
  │ ssh_allowed_cidr deve ser vazio ou um único IPv4 no formato /32 (ex.: 203.0.113.10/32).
```

### Indisponibilidade de AZs

Se a conta Learner Lab tiver menos de duas AZs ativas em `us-east-1`, o data source retornará uma lista com menos elementos e as referências a `names[1]` causarão erro de índice em tempo de plan. O operador deve verificar AZs disponíveis com `aws ec2 describe-availability-zones --region us-east-1` antes de aplicar.

### CIDR da VPC e sobreposição

VPCs com CIDR sobreposto na mesma conta não conflitam entre si; a sobreposição só importa em peering ou VPN. Mesmo assim, o CIDR é variável (`vpc_cidr`) e as quatro subnets derivam dele com `cidrsubnet`, então trocar o bloco da VPC não exige mudar o módulo.

---

## Testing Strategy

Este módulo é IaC declarativo. A verificação usa só o que o projeto de fato executa:

| Verificação | Quando | O que confere | Requisitos |
|---|---|---|---|
| `terraform fmt -check -recursive terraform/` e `terraform validate` | antes de cada commit e no CI (`terraform-validate.yml`) | sintaxe HCL, referências, tipos | 1–11 (estrutura) |
| `terraform plan` na raiz, com `ssh_allowed_cidr` preenchido (um `/32`) | `terraform plan` local e workflow `terraform-plan.yml` (PR, push em `feature/**` e manual) | VPC, 4 subnets com os CIDRs esperados, IGW, 2 route tables, 4 associações, `sg-app` com 80 e 22, `sg-db` com 5432 do `sg-app` e sem egress, nenhum `aws_iam_*` | 1–11 |
| `terraform plan -var="ssh_allowed_cidr=0.0.0.0/0"` na raiz | uma vez, como evidência | o plan falha na `validation` e nada é criado | 8.3 |
| revisão do plan | parecer da revisão antes de qualquer `apply` | regras de SG e ausência de rota de saída na RT privada | 6, 7, 8, 9 |
| `terraform apply` + health-check (opcional) | sessão do Learner Lab, seguida de `destroy` | Moodle responde no DNS público; o RDS não é alcançável de fora | ponta a ponta |

Fora do escopo (evolução): testes de política sobre `terraform show -json` com Conftest/OPA e testes com `terraform test`.

## Ajustes manuais após a geração pelo Kiro

Esta Spec foi gerada pelo Kiro IDE (agente Spec, fluxo requirements-first) e revisada antes da implementação. Ajustes
feitos manualmente em 02/12/2026, com o motivo (os 12 itens do parecer V02 foram consolidados nas linhas 1–9; as linhas
10 e 11 vêm dos pareceres V03 e V04):

| # | Onde | O que o Kiro gerou | Ajuste | Motivo |
|:-:|---|---|---|---|
| 1 | §10, Req 9.3, tarefa 7 | "o Terraform cria o egress padrão"; omitir o bloco `egress`; `revoke_rules_on_delete` como estratégia | `egress = []` explícito; texto corrigido | quem cria o egress padrão é a AWS, o Terraform o remove; omitir o bloco deixa o egress sem gestão contra drift; `revoke_rules_on_delete` só age na exclusão |
| 2 | §9, Req 8.3, tarefa 1 | validation recusava só a string `"0.0.0.0/0"` | exige IPv4 `/32` | `10.0.0.0/0` e `1.2.3.4/0` passavam (testado no Terraform 1.16); o contrato pede "o seu IP /32" |
| 3 | §9, Error Handling, Testing | "`terraform validate` falha" com CIDR inválido | "`terraform plan` falha" | testado: o `validate` não avalia `validation` de variável |
| 4 | §3–4, tarefa 3 | CIDRs literais nas subnets | `cidrsubnet(var.vpc_cidr, 8, n)` | a VPC usa variável; com CIDR literal, trocar a VPC deixaria as subnets fora dela |
| 5 | Req 1, §2 | DNS justificado só pelo RDS | inclui o DNS público da EC2 como URL do Moodle | alinhamento com o contrato (Route 53 indisponível no Lab) |
| 6 | Error Handling | "dependência circular" resolvida por `revoke_rules_on_delete` | seção removida | não há ciclo: `sg_db` depende de `sg_app` e é destruído primeiro |
| 7 | Testing Strategy | Conftest/OPA e planos em CI que o projeto não terá | reescrita com o que é executado | não prometer verificação que não existe |
| 8 | tarefas 1, 6, 8 | rastreabilidade e comandos imprecisos | cobertura corrigida; `init -backend=false`; módulo instanciado na raiz | o plan só mostra o módulo se a raiz o instanciar |
| 9 | diagrama, nomes | SGs desenhados dentro das subnets; nomes literais | EC2/RDS nas subnets certas; nomes com `var.project_name` | SG é recurso da VPC; a 1b é reserva; `project_name` existia sem uso |
| 10 | Req 8.3 | (ajuste 2 dizia "antes de qualquer chamada à API") | "o plan falha e nenhum recurso é criado" | o plan de recusa real (parecer V03) leu data sources antes do erro; a garantia verdadeira é que nada é criado |
| 11 | Testing Strategy; tarefa 8 | `scripts/validar.sh` (citado no plano do projeto, nunca criado); "cinco outputs" | plan local + workflow; o módulo tem **seis** outputs | o 6º output, `availability_zones`, foi acrescentado na E4 para fixar o RDS na mesma AZ da EC2 (parecer V04) |

Detalhes e pareceres: `docs/processo/relatorio-kiro.md` e `docs/processo/pareceres/V02.md`.
