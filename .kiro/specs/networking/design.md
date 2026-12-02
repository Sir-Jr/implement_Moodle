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
│          │ [SG_App]    │  │   [SG_App]      │                                │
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
│          │  [SG_DB]    │  │   [SG_DB]        │                                │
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
│   │  Egress:  (nenhuma regra — egress padrão AWS removido explicitamente)│   │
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

Ambos os atributos DNS são necessários para que a AWS gere nomes DNS para instâncias EC2 e endpoints RDS, permitindo que o Moodle conecte ao banco pelo hostname em vez do IP.

**Mapeia:** Req 1.1, 1.2, 1.3, 1.4

---

### 3. Subnets Públicas — `aws_subnet.public_a` e `aws_subnet.public_b`

| Argumento                    | `public_a`                              | `public_b`                              |
|------------------------------|-----------------------------------------|-----------------------------------------|
| `vpc_id`                     | `aws_vpc.main.id`                       | `aws_vpc.main.id`                       |
| `cidr_block`                 | `10.0.1.0/24`                           | `10.0.2.0/24`                           |
| `availability_zone`          | `names[0]`                              | `names[1]`                              |
| `map_public_ip_on_launch`    | `true`                                  | `true`                                  |
| `tags.Name`                  | `moodle-challenge-public-a`             | `moodle-challenge-public-b`             |

**Mapeia:** Req 2.1, 2.2, 2.3, 2.4, 2.5

---

### 4. Subnets Privadas — `aws_subnet.private_a` e `aws_subnet.private_b`

| Argumento                    | `private_a`                             | `private_b`                             |
|------------------------------|-----------------------------------------|-----------------------------------------|
| `vpc_id`                     | `aws_vpc.main.id`                       | `aws_vpc.main.id`                       |
| `cidr_block`                 | `10.0.101.0/24`                         | `10.0.102.0/24`                         |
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

**Decisão de design:** A regra SSH não deve existir quando `ssh_allowed_cidr` está vazio, pois a ausência de um bloco de firewall é mais segura do que uma regra negando tudo. Existem duas abordagens válidas em HCL:

**Abordagem recomendada — `dynamic` block:**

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
  description = "CIDR autorizado na porta 22 do SG_App. Vazio = sem regra SSH."
  type        = string
  default     = ""
  validation {
    condition     = var.ssh_allowed_cidr == "" || (
      can(cidrnetmask(var.ssh_allowed_cidr)) &&
      var.ssh_allowed_cidr != "0.0.0.0/0"
    )
    error_message = "ssh_allowed_cidr deve ser vazio ou um CIDR válido diferente de 0.0.0.0/0."
  }
}
```

A função `can(cidrnetmask(...))` verifica que a string é um CIDR sintaticamente válido. A condição adicional `!= "0.0.0.0/0"` impede exposição irrestrita da porta 22, mesmo que o CIDR seja tecnicamente válido.

**Comportamento esperado:**

| `ssh_allowed_cidr`     | Resultado                                     |
|------------------------|-----------------------------------------------|
| `""`                   | Nenhuma regra SSH criada                      |
| `"203.0.113.10/32"`    | Regra TCP/22 criada para esse CIDR            |
| `"0.0.0.0/0"`          | `terraform validate` falha com mensagem clara |
| `"not-a-cidr"`         | `terraform validate` falha via `can()`        |

**Mapeia:** Req 8.1, 8.2, 8.3

---

### 10. Security Group do Banco de Dados — `aws_security_group.sg_db`

| Argumento              | Valor                          |
|------------------------|--------------------------------|
| `name`                 | `moodle-challenge-sg-db`       |
| `vpc_id`               | `aws_vpc.main.id`              |
| `revoke_rules_on_delete` | `true`                       |
| `tags.Name`            | `moodle-challenge-sg-db`       |

**Regra de ingress:**

| Protocolo | Porta  | Origem (security group)      | Descrição                        |
|-----------|--------|------------------------------|----------------------------------|
| `tcp`     | `5432` | `aws_security_group.sg_app.id` | PostgreSQL exclusivo da EC2    |

A regra usa `security_groups = [aws_security_group.sg_app.id]` em vez de um bloco CIDR. Isso garante que somente a EC2 que usa o `SG_App` pode conectar ao RDS, independentemente de qual IP privado ela tenha recebido — eliminando a necessidade de gerenciar CIDRs das subnets públicas manualmente.

**Por que o SG_DB não tem regra de egress:**

Por padrão, o Terraform cria um SG com uma regra de egress implícita `0.0.0.0/0` para todo o tráfego de saída quando o bloco `egress` é omitido. Para o RDS, todo tráfego de saída é desnecessário: o banco de dados não precisa iniciar conexões externas.

Duas estratégias para remover esse egress padrão:

1. **`revoke_rules_on_delete = true`** (definido no recurso): garante que as regras são revogadas ao destruir o SG, evitando erros de dependência.
2. **Omissão deliberada do bloco `egress`** com um comentário explícito no código, combinada com documentação desta seção, para que a ausência seja claramente intencional e não acidental.

A abordagem recomendada é declarar **explicitamente zero regras de egress** não adicionando nenhum bloco `egress` ao recurso `aws_security_group.sg_db`. O Terraform interpretará a ausência do bloco como "sem regras de egress gerenciadas pelo Terraform", e o `revoke_rules_on_delete = true` garante limpeza correta.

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

> **Nota sobre a abordagem:** Este módulo é Terraform — configuração IaC declarativa. Property-based testing (PBT) não se aplica aqui, pois não há funções com espaço de entrada variável para testar com geradores aleatórios. As propriedades abaixo são **invariantes lógicos** verificados por inspeção estática do código, `terraform validate`, `terraform plan` e policy checks (Conftest/OPA). Elas documentam o que o módulo deve garantir em qualquer execução correta.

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
- Se `ssh_allowed_cidr` é um CIDR válido e diferente de `"0.0.0.0/0"`, então exatamente uma regra de ingress na porta 22 é criada com esse CIDR como origem.
- Se `ssh_allowed_cidr == "0.0.0.0/0"` ou é sintaticamente inválido, então `terraform validate` falha antes de qualquer recurso ser provisionado.

**Validates: Requirements 8.1, 8.2, 8.3**

---

### Property 6: Ausência de recursos IAM

Para qualquer arquivo `.tf` pertencente ao módulo `networking`, não existe nenhum recurso do tipo `aws_iam_*`.

**Validates: Requirements 10.1**

---

## Error Handling

### Valor inválido de `ssh_allowed_cidr`

A validação da variável `ssh_allowed_cidr` ocorre em tempo de `terraform validate` / `terraform plan`, antes de qualquer chamada à API AWS. A mensagem de erro explícita guia o operador:

```
Error: Invalid value for variable
  on variables.tf line N, in variable "ssh_allowed_cidr":
  │   N: variable "ssh_allowed_cidr" {
  │
  │ ssh_allowed_cidr deve ser vazio ou um CIDR válido diferente de 0.0.0.0/0.
```

### Falha de dependência circular no SG_DB

O SG_DB referencia `aws_security_group.sg_app.id`. Se o SG_App for destruído antes do SG_DB, a AWS rejeita a operação. O argumento `revoke_rules_on_delete = true` no SG_DB instrui o Terraform a revogar as regras antes de destruir o grupo, resolvendo dependências circulares automaticamente.

### Indisponibilidade de AZs

Se a conta Learner Lab tiver menos de duas AZs ativas em `us-east-1`, o data source retornará uma lista com menos elementos e as referências a `names[1]` causarão erro de índice em tempo de plan. O operador deve verificar AZs disponíveis com `aws ec2 describe-availability-zones --region us-east-1` antes de aplicar.

### Conflito de CIDR com VPCs existentes

O CIDR `10.0.0.0/16` pode conflitar com VPCs existentes na conta. Usar o parâmetro `vpc_cidr` como variável em vez de valor fixo no código permite substituição sem alterar o módulo.

---

## Testing Strategy

Este módulo é IaC declarativo — não há lógica de transformação em código imperativo. A estratégia de testes usa as ferramentas adequadas para o domínio:

### Verificação estática (`terraform validate`)

Executado em CI a cada pull request. Verifica:
- Sintaxe HCL válida.
- Referências de recursos existentes.
- Validação de variáveis (incluindo `ssh_allowed_cidr`).

Cobertura dos requisitos: Req 1–11 (presença e corretude estrutural básica).

### Revisão de plano (`terraform plan`)

Executado em CI com variáveis de teste. O plano é revisado para verificar:
- Presença dos recursos esperados (VPC, 4 subnets, IGW, 2 route tables, 4 associações, SG_App, SG_DB).
- Ausência de recursos `aws_iam_*`.
- Corretude dos CIDRs e atributos DNS.

Cobertura dos requisitos: Req 1–9, Req 10, Req 11.

### Testes de conformidade de política (Conftest/OPA)

Policy checks aplicados ao output do `terraform plan` em formato JSON (`terraform show -json`). Verificam:

| Política                                              | Requisito    |
|-------------------------------------------------------|--------------|
| Todos os CIDRs de subnet ⊂ `10.0.0.0/16`              | Req 2.5, 3.5 |
| CIDRs de subnets são disjuntos entre si               | Req 2.5, 3.5 |
| `aws_route_table.private` sem rota `0.0.0.0/0`        | Req 6.3, 6.4 |
| SG_DB sem `cidr_blocks` em ingress na porta 5432      | Req 9.2      |
| SG_DB sem regras de egress                            | Req 9.3      |
| Ausência de `aws_iam_*` no plano                      | Req 10.1     |

### Testes de comportamento condicional (dois exemplos)

Dois planos separados, executados em CI:

| Cenário                              | `ssh_allowed_cidr`      | Verificação                                 |
|--------------------------------------|-------------------------|---------------------------------------------|
| SSH habilitado para IP corporativo   | `"203.0.113.10/32"`     | Plano contém regra TCP/22 com esse CIDR     |
| SSH desabilitado (padrão)            | `""`                    | Plano não contém nenhuma regra TCP/22       |

### Teste de validação de entrada inválida

```bash
# Deve falhar com mensagem de erro sobre ssh_allowed_cidr
terraform validate -var="ssh_allowed_cidr=0.0.0.0/0"
```

Verifica o Req 8.3.

### Teste de integração (ambiente Learner Lab)

Um `terraform apply` em ambiente de sandbox valida o comportamento real:
- Recursos criados com as tags e CIDRs corretos.
- Conectividade HTTP da EC2 pública confirmada.
- Acesso ao RDS somente a partir da EC2 (SG_App).
- Sem acesso externo ao RDS.

Cobertura: validação end-to-end de todos os requisitos.
