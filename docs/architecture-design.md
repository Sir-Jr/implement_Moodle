# Design de Arquitetura — Moodle na AWS (Learner Lab)

> **Autoria:** Sirlande Martins (RA 6325269) · **Disciplina:** DevOps 2026.2 — UniFAAT
> **Versão:** 1.7 (E11) · **Data:** 08/12/2026 · **Região:** `us-east-1`
>
> Este documento é o **contrato da solução**: o código Terraform implementa o que está aqui, a Spec do
> Kiro (`.kiro/specs/networking/`) parte daqui, e a revisão confere o código contra ele. Mudou o código,
> muda este documento no mesmo commit.
>
> Onde o template do desafio (`CHALLENGE.md`, rubrica) diverge do enunciado da Prova P2, segui o enunciado
> da prova: EC2 `t3.micro`, `iam_instance_profile = "LabInstanceProfile"`, duas subnets públicas e workflow
> de plan disparado por Pull Request. As justificativas estão em [Decisões de Design](#decisões-de-design).

---

## Visão Geral

A infraestrutura disponibiliza o Moodle 4.1 — LMS de código aberto — na AWS, reproduzindo na nuvem o mesmo
ambiente validado localmente com Docker Compose, mas trocando o PostgreSQL em contêiner por um banco gerenciado.
Todo o provisionamento é feito com Terraform, em três módulos com responsabilidades separadas: `networking`
(VPC, subnets, roteamento e security groups), `database` (RDS PostgreSQL 15) e `compute` (EC2 que executa o
Moodle). A composição na raiz liga os módulos só por outputs e inputs, sem um módulo ler recursos internos de outro.

O tráfego entra pela Internet, passa pelo Internet Gateway e chega à instância EC2 `t3.micro` (Amazon Linux 2023)
numa subnet pública, na porta 80. Na EC2, o `user_data.sh` instala o Docker Engine e o Docker Compose v2 no
primeiro boot, clona este repositório, gera o arquivo `.env` a partir dos parâmetros de conexão entregues pelo
módulo `database`, constrói a imagem do Moodle a partir do mesmo `docker/Dockerfile` usado localmente e sobe
**somente o serviço `moodle`** (o banco é o RDS). Em seguida executa a instalação não interativa do Moodle pela
linha de comando, já apontando para o RDS, para que a URL pública responda com o site pronto.

O banco RDS PostgreSQL 15 (`db.t3.micro`) fica em subnets privadas, sem IP público e sem rota para a Internet;
só aceita conexões na porta 5432 vindas do security group da EC2. As decisões de alto nível foram: (1) respeitar
as restrições do Learner Lab — nada de IAM próprio, Route 53, ACM ou CloudFront; (2) menor privilégio em rede e
em credenciais; (3) custo mínimo compatível com a carga de estudo; (4) paridade entre o ambiente local e a nuvem,
usando o mesmo Dockerfile; (5) tudo reprodutível por código, inclusive este diagrama (`docs/diagrama/arquitetura.py`).

## Diagrama de Arquitetura

Diagrama com os ícones oficiais de serviço da AWS, gerado como código (`python docs/diagrama/arquitetura.py`):

![Arquitetura AWS do Moodle](img/arquitetura-aws.png)

Visão em texto, com o fluxo de dados do usuário até o banco:

```text
                     Internet (usuários, navegador)
                                  │ HTTP :80
                                  ▼
┌──────────────────────── VPC 10.0.0.0/16 (us-east-1) ─────────────────────────┐
│                         ┌──────────────────────┐                             │
│                         │   Internet Gateway   │                             │
│                         └──────────┬───────────┘                             │
│       RT pública: 0.0.0.0/0 → IGW  │  (associada às 2 subnets públicas)      │
│                                    ▼                                         │
│ ┌─ us-east-1a ──────────────────────────────┐ ┌─ us-east-1b ──────────────┐  │
│ │ Subnet pública 10.0.1.0/24                │ │ Subnet pública            │  │
│ │ ┌─ sg-app ──────────────────────────────┐ │ │ 10.0.2.0/24 (reserva)     │  │
│ │ │ in : 80 ← 0.0.0.0/0                   │ │ │                           │  │
│ │ │ in : 22 ← ssh_allowed_cidr (opcional) │ │ │                           │  │
│ │ │ out: tudo                             │ │ │                           │  │
│ │ │ EC2 t3.micro · AL2023 · IMDSv2        │ │ │                           │  │
│ │ │  └─ Docker: contêiner moodle (:80)    │ │ │                           │  │
│ │ └───────────────────┬───────────────────┘ │ │                           │  │
│ │                     │ PostgreSQL :5432    │ │                           │  │
│ │ Subnet privada      ▼ 10.0.101.0/24       │ │ Subnet privada            │  │
│ │ ┌─ sg-db ───────────────────────────────┐ │ │ 10.0.102.0/24             │  │
│ │ │ in : 5432 ← somente sg-app            │ │ │ (2ª AZ do DB Subnet Group)│  │
│ │ │ out: nenhuma regra                    │ │ │                           │  │
│ │ │ RDS PostgreSQL 15 · db.t3.micro       │ │ │                           │  │
│ │ │ publicly_accessible = false           │ │ │                           │  │
│ │ └───────────────────────────────────────┘ │ │                           │  │
│ └───────────────────────────────────────────┘ └───────────────────────────┘  │
│   RT privada: só a rota local 10.0.0.0/16 (sem NAT, sem saída à Internet)    │
└──────────────────────────────────────────────────────────────────────────────┘
  EC2 ← iam_instance_profile = "LabInstanceProfile" (pré-existente no Lab)
```

## Decisões de Design

Cada linha é um registro de decisão resumido (contexto → escolha → consequência).

| Componente | Escolha | Justificativa |
|---|---|---|
| Tipo de instância EC2 | `t3.micro` (2 vCPU, 1 GiB) | Exigido pelo enunciado da prova e é o menor custo compatível com o Learner Lab. Consequência: 1 GiB é pouco para construir a imagem do Moodle e rodar o PHP; o `user_data.sh` cria **2 GiB de swap** antes do build. Em produção, `t3.medium` (como sugere o template) seria o mínimo. |
| Engine do banco de dados | RDS PostgreSQL 15 | Mesma versão do contêiner `postgres:15` do ambiente local, então o que foi validado localmente vale na nuvem. O Moodle 4.1 suporta PostgreSQL 12+. Gerenciado: backup, patch e failover ficam com a AWS. |
| Classe da instância RDS | `db.t3.micro`, 20 GB gp3, Single-AZ | Custo mínimo, suficiente para carga de estudo. 20 GB é o mínimo do gp3 no RDS. Multi-AZ dobraria o custo sem ganho em laboratório. |
| AMI da EC2 | Amazon Linux 2023 (mais recente, via `data "aws_ami"`) | Distribuição atual da AWS, com Docker no repositório oficial (`dnf install docker`), IMDSv2 por padrão. A busca por data source evita fixar um ID de AMI que expira. |
| Topologia de rede | 2 subnets públicas + 2 privadas, em 2 AZs | O enunciado pede ≥ 2 de cada. O DB Subnet Group exige 2 AZs. A 2ª subnet pública fica de reserva para um ALB/ASG futuro (um ALB exige 2 AZs). |
| Plano de endereçamento | VPC `10.0.0.0/16`; públicas `10.0.1.0/24`, `10.0.2.0/24`; privadas `10.0.101.0/24`, `10.0.102.0/24` | O terceiro octeto indica o tipo (1–99 público, 101+ privado), o que facilita ler logs e regras. Cada /24 tem 251 IPs úteis, com espaço para crescer. |
| Saída das subnets privadas | Sem NAT Gateway | O RDS não precisa de Internet (os patches são da AWS). Um NAT custaria cerca de US$ 33/mês e abriria uma saída que não é usada. |
| Acesso IAM na EC2 | `iam_instance_profile = "LabInstanceProfile"` | O Learner Lab bloqueia a criação de IAM (deny explícito na role `voclabs`). O perfil pré-existente dá à EC2 as permissões da `LabRole` sem nenhum recurso IAM no código. |
| Acesso administrativo | SSH **condicional**: a regra da porta 22 só existe se `ssh_allowed_cidr` for informado (um `/32`) | Atende ao enunciado (22 restrito ao IP) sem deixar a porta aberta por padrão. Sem SSH, o acesso administrativo seria pelo Session Manager, **se** a `LabRole` permitir (não testado: no apply de 02/12 o boot foi acompanhado pelo log do sistema e pelo HTTP, sem acesso à instância). O `plan` de evidência roda com `ssh_allowed_cidr` preenchido, para a regra 22 exigida pelo enunciado aparecer. |
| Implantação do Moodle | `user_data.sh` via `templatefile`: Docker + Compose v2 → `git clone` do fork → `.env` gerado → `docker build` + `docker compose -f docker-compose.aws.yml up -d --no-build` → instalação CLI | Usa o mesmo Dockerfile do ambiente local (paridade). Um compose próprio para a AWS sobe só o serviço `moodle`. A instalação CLI é necessária porque a imagem não lê as variáveis `MOODLE_DATABASE_*` (não há script de entrada que gere o `config.php`). |
| Credenciais | Variáveis `sensitive = true`; valores em `terraform.tfvars` (ignorado) ou `TF_VAR_*`; no CI, só as 3 credenciais do Lab são secrets e as senhas do plan são geradas e mascaradas no próprio job | Nenhuma senha no código nem em commit. Ver [Segurança](#segurança) para o risco residual do `user_data`. |
| Estado do Terraform | Local, ignorado pelo Git | O enunciado não pede backend remoto, e o SCP do Learner Lab bloqueia `GetBucketObjectLockConfiguration`, o que quebrou o refresh de bucket S3 na Aula 05. Backend S3 + DynamoDB fica como evolução. |
| Workflow de plan | `pull_request` (com o plan comentado na PR) + `push` em `feature/**` + `workflow_dispatch` | O enunciado pede execução a cada PR; o template sugere dispatch manual; o push em `feature/**` valida o plan durante o desenvolvimento sem abrir PR. |
| Tags | `default_tags` no provider: `Project`, `Owner`, `Environment`, `ManagedBy`, `DataClassification` | Governança: todo recurso fica rastreável a um projeto e a uma classificação de dados, sem repetir tags em cada bloco. |

## Componentes

### VPC

`aws_vpc` **`moodle-challenge-vpc`**: CIDR `10.0.0.0/16`, região `us-east-1`, `enable_dns_support = true` e
`enable_dns_hostnames = true`. Os hostnames DNS são necessários para a EC2 receber o DNS público
(`ec2-x-x-x-x.compute-1.amazonaws.com`), que serve de URL do Moodle (`wwwroot`) e substitui o Route 53, bloqueado no Lab.

### Subnets

| Nome | Tipo | CIDR | AZ | Hospeda |
|---|---|---|---|---|
| `moodle-challenge-public-a` | pública (`map_public_ip_on_launch = true`) | `10.0.1.0/24` | `us-east-1a` | EC2 do Moodle |
| `moodle-challenge-public-b` | pública | `10.0.2.0/24` | `us-east-1b` | reserva (ALB/ASG futuro) |
| `moodle-challenge-private-a` | privada | `10.0.101.0/24` | `us-east-1a` | RDS (AZ fixada = mesma AZ da EC2) |
| `moodle-challenge-private-b` | privada | `10.0.102.0/24` | `us-east-1b` | 2ª AZ do DB Subnet Group |

As AZs vêm do data source `aws_availability_zones` (as duas primeiras disponíveis), em vez de nomes fixos no código.

### Internet Gateway e Route Table

O `aws_internet_gateway` **`moodle-challenge-igw`** fica anexado à VPC. A `aws_route_table` **pública** tem a rota
`0.0.0.0/0 → IGW` e está associada às duas subnets públicas. A route table **privada** tem só a rota local
(`10.0.0.0/16`), está associada às duas subnets privadas e, de propósito, não tem rota para a Internet nem NAT.

### Security Group — EC2

**`sg-app`** (`moodle-challenge-sg-app`):

| Direção | Porta | Protocolo | Origem/Destino | Motivo |
|---|---|---|---|---|
| Entrada | 80 | TCP | `0.0.0.0/0` | acesso público ao Moodle (HTTP; o ACM não está disponível no Lab) |
| Entrada | 22 | TCP | `var.ssh_allowed_cidr` (ex.: `IP/32`) | administração; **regra criada só se a variável for informada** |
| Saída | todas | todos | `0.0.0.0/0` | `dnf`, `git clone`, imagens Docker e conexão com o RDS |

### Security Group — RDS

**`sg-db`** (`moodle-challenge-sg-db`):

| Direção | Porta | Protocolo | Origem/Destino | Motivo |
|---|---|---|---|---|
| Entrada | 5432 | TCP | **security group `sg-app`** (referência, não CIDR) | só a EC2 do Moodle conversa com o banco |
| Saída | — | — | **nenhuma regra** | o banco só responde a conexões; o Terraform remove o egress padrão "allow all" |

A origem por referência de security group, e não por IP, continua valendo se a EC2 for recriada com outro IP,
e nenhuma outra máquina da VPC herda o acesso.

### Instância EC2

`aws_instance` **`moodle-challenge-app`**: `t3.micro`, Amazon Linux 2023 (`data "aws_ami"`, mais recente),
subnet `public-a`, `sg-app`, `iam_instance_profile = "LabInstanceProfile"`, disco raiz de 20 GB gp3 **criptografado**
e metadados com **IMDSv2 obrigatório** (`http_tokens = "required"`). O `aws_key_pair` só é criado se `ec2_public_key`
for informada, assim como a regra de SSH.

O `user_data.sh` (renderizado com `templatefile`) executa no primeiro boot:

1. `set -euo pipefail`, **sem `set -x`** (o rastreamento gravaria as senhas no log do cloud-init); as etapas são
   registradas em `/var/log/moodle-bootstrap.log`, sem valores sensíveis, e um `trap` registra a linha que falhar.
2. Cria 2 GiB de swap (a `t3.micro` tem 1 GiB de RAM).
3. Instala Docker Engine e git pelo `dnf` e o plugin **Docker Compose v2** (versão fixada por variável,
   `compose_version`) a partir do release oficial no GitHub, **conferindo o SHA-256** publicado no mesmo release.
4. Clona este repositório (URL e branch por variável) em `/opt/moodle`. **Premissa:** o fork é público; sem isso o
   `git clone` anônimo falha.
5. Gera `/opt/moodle/docker/.env` (`umask 077` + `chmod 600`, dono root) com host, porta, nome, usuário e senha do RDS
   e com a conta do administrador do Moodle, mais `PGSSLMODE=require` (o cliente PostgreSQL também exige TLS).
6. Constrói a imagem `moodle-aws:latest` com o mesmo `docker/Dockerfile` do ambiente local e sobe
   `docker compose -f docker-compose.aws.yml up -d --no-build`: só o serviço `moodle`, porta 80 do host, sem banco local.
7. Lê o DNS público pelo IMDSv2 e roda `admin/cli/install.php --non-interactive` dentro do contêiner, com o
   `wwwroot` público, o banco no RDS e `--chmod=2770` no dataroot. As senhas vêm do ambiente do contêiner (`env_file`):
   não aparecem no comando `docker compose exec` do host, mas ficam no argv do processo `php` durante os minutos da
   instalação (ver riscos residuais). Se o `config.php` já existir (script reexecutado à mão), a instalação é pulada;
   o cloud-init roda o `user_data` só no primeiro boot da instância. O driver PostgreSQL do Moodle
   usa a extensão PHP **`pgsql`** (funções `pg_*`), que o `docker/Dockerfile` do template não instalava (só
   `pdo_pgsql`); ela foi adicionada ao Dockerfile, o que vale também para o ambiente local.
8. Espera até 5 minutos a página de login responder **HTTP 200** em `http://localhost` com o cabeçalho `Host` igual ao
   DNS público (o `wwwroot`), e registra sucesso ou falha no log.

Volumes do contêiner na EC2: `moodle_code` (código em `/var/www/html`) e `moodle_data` (arquivos em `/var/moodledata`).
Como o código fica num volume, um novo `docker build` só vale depois de remover o volume `moodle_code`.

**Validação antes do boot.** As senhas vão para um `.env` lido pelo Compose e para o shell do contêiner. Por isso as
variáveis `db_password` e `moodle_admin_password` só aceitam letras, números e `!%*+,.:;=?^_~-`: ficam de fora `$`
(interpolação do Compose), `'`, `` ` ``, `\` e `#`. A senha do administrador segue a política padrão do Moodle
(minúscula, maiúscula, número e símbolo). Assim um valor problemático falha no `terraform plan`, e não no meio do boot.

O IMDSv2 é configurado com `http_put_response_hop_limit = 1` (padrão): o token não atravessa o salto extra da rede
do Docker, então os contêineres **não** alcançam o serviço de metadados nem as credenciais da instância. O
`user_data.sh` lê o IMDS no host, fora dos contêineres.

Outputs do módulo: `public_ip`, `public_dns` (e `instance_id`).

### Outputs da raiz

| Output | Origem | Uso |
|---|---|---|
| `moodle_url` | `http://` + `module.compute.public_dns` | endereço para abrir o Moodle |
| `public_ip`, `public_dns` | `module.compute` | URL do Moodle e `scripts/health-check.sh` |
| `ec2_public_dns` | `module.compute.public_dns` | nome pedido pela rubrica do template |
| `rds_endpoint` | `module.database` (host:porta) | diagnóstico; o banco só é alcançável de dentro da VPC |
| `vpc_id` | `module.networking` | rastreio no console |

Senha e usuário do banco **não** saem como output da raiz: ficam só entre os módulos, marcados como sensíveis.

### RDS PostgreSQL

`aws_db_instance` **`moodle-challenge-db`**: engine `postgres`, versão `15` (última minor disponível), classe
`db.t3.micro`, 20 GB `gp3`, `storage_encrypted = true`, **Single-AZ**, `publicly_accessible = false`,
`db_subnet_group_name` = `aws_db_subnet_group` com as duas subnets privadas (2 AZs) e `vpc_security_group_ids = [sg-db]`.
`availability_zone` é **fixada na 1ª AZ** (a mesma da EC2): sem isso, um RDS Single-AZ pode ser criado em qualquer AZ do
subnet group, e o tráfego EC2 → RDS entre AZs seria cobrado e teria mais latência.
Por ser ambiente de laboratório: `skip_final_snapshot = true`, `deletion_protection = false` e
`apply_immediately = true` (o `destroy` precisa funcionar no fim da sessão). Backup automático com
`backup_retention_period = 1` dia, janela de backup `06:00-06:30` UTC e de manutenção `dom 07:00-07:30` UTC
(madrugada no Brasil), `auto_minor_version_upgrade = true` e `copy_tags_to_snapshot = true`.

**Conexão cifrada obrigatória.** Um `aws_db_parameter_group` próprio (família `postgres15`) define
`rds.force_ssl = 1`: o RDS recusa conexões sem TLS. O Moodle conecta pelo `libpq`, cujo `sslmode` padrão (`prefer`)
negocia TLS sozinho quando o servidor oferece; além disso, o `.env` da EC2 define `PGSSLMODE=require`, então o cliente
também exige cifragem e a intenção fica explícita no código.
O backup de 1 dia e o parameter group dependiam das restrições do Learner Lab, que o `plan` não consulta: **ambos foram
aceitos no `apply` de 02/12/2026** (18 recursos criados, Moodle instalado no RDS com SSL obrigatório).

**Validação das credenciais na raiz.** As variáveis `db_name`, `db_username` e `db_password` têm `validation` com as
regras do RDS (nome e usuário começando por letra, só letras, números e `_`; usuário diferente de `rdsadmin`; senha de
8 a 128 caracteres, sem `/`, `"`, `@` ou espaço). Um valor inválido falha no `terraform plan`, e não depois de minutos
de `apply`.

Outputs do módulo, consumidos pelo `compute`: `db_host`, `db_port`, `db_name`, `db_username` (sensível),
`db_password` (sensível) e `db_endpoint` (host:porta, para diagnóstico).

## Segurança

**Isolamento de rede.** O RDS está em subnets privadas, sem IP público (`publicly_accessible = false`) e numa route
table sem saída para a Internet. Mesmo que alguém descubra o endpoint, não existe caminho de rede da Internet até
ele: o único caminho é EC2 → `sg-db`.

**Menor privilégio nos security groups.** O `sg-db` aceita só a porta 5432 e só do `sg-app`, por referência, e não
tem regra de saída. O `sg-app` abre apenas a 80 ao público; a 22 só existe se um CIDR específico for informado, e a
variável tem `validation` que **recusa `0.0.0.0/0`**.

**Credenciais.** Usuário e senha do banco são variáveis `sensitive = true`, sem valor padrão; os valores ficam em
`terraform.tfvars` ou `TF_VAR_*`, ambos fora do Git (`.gitignore` cobre `*.tfvars`, `.env`, `*.tfstate*` e
`.terraform/`). No GitHub Actions, as credenciais do Learner Lab (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`,
`AWS_SESSION_TOKEN`) ficam em **Secrets**; as senhas do banco e do admin não são secrets: o workflow gera valores aleatórios
descartáveis para o plan e os mascara no log. O workflow tem permissões mínimas (`contents: read`,
`pull-requests: write`). Como verificação local da autoria (fora do repositório), um hook de pre-commit procura chaves, tokens, números de conta e
senhas antes de cada commit; no repositório, o `pytest` confere o `.gitignore` e a ausência de credenciais no Compose.

**IAM.** Nenhum recurso `aws_iam_*` é declarado. A EC2 usa o `LabInstanceProfile` pré-existente, e o IMDSv2
obrigatório impede que uma falha de SSRF no PHP leia as credenciais temporárias da instância com uma simples requisição GET.

**Criptografia em repouso.** O disco da EC2 (EBS) e o armazenamento do RDS são criptografados com chaves gerenciadas pela AWS (KMS).

**Riscos residuais, declarados com honestidade:**

| Risco | Por que existe | Mitigação aqui | Em produção |
|---|---|---|---|
| Senhas do banco e do administrador no `user_data` | o `templatefile` embute os valores; o `user_data` pode ser lido por quem tem `ec2:DescribeInstanceAttribute` na conta e, de dentro da instância, pelo IMDS | conta do Lab é individual; IMDSv2; `.env` com `chmod 600`; sem `set -x` | AWS Secrets Manager ou SSM Parameter Store (SecureString), lido no boot pela role da instância |
| Senhas no `terraform.tfstate` | o Terraform grava atributos sensíveis em texto no estado | estado local, fora do Git | backend S3 criptografado, com acesso restrito e versionamento |
| Tráfego HTTP sem TLS | o ACM e o Route 53 não estão disponíveis no Learner Lab | **usar apenas dados fictícios** (ver Governança) | ALB + certificado ACM + redirecionamento 80→443 |
| Binário do Compose baixado do GitHub no boot | o `dnf` do AL2023 não traz o plugin Compose v2 | versão fixada + conferência do SHA-256 do release (protege contra corrupção, não contra um release comprometido) | imagem própria (AMI ou ECR) com as ferramentas já instaladas e assinadas |
| Senhas no argv do `php install.php` | o `install.php` só recebe as credenciais por parâmetro | janela de minutos no primeiro boot, instância de uso único, sem outros usuários locais | instalação a partir de um `config.php` gerado com as credenciais lidas do Secrets Manager |
| Chaves temporárias do Lab em secrets do GitHub | a prova exige `AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY` e `AWS_SESSION_TOKEN` no workflow | credenciais de ~4 h, repositório com um único autor, `permissions` mínimas e actions fixadas por SHA no workflow | **OIDC**: o GitHub emite um token de identidade do workflow e a AWS o troca por credenciais de minutos para uma role só de leitura (plan); nenhuma chave guardada no GitHub. Não aplicado: o Lab bloqueia criar o OIDC provider e a role |
| Porta 80 aberta ao mundo | requisito funcional (site público) | só o Apache escuta; o SSH fica fechado por padrão | WAF na frente do ALB |

### Varredura de segurança (Trivy)

Além da revisão manual, a configuração foi varrida com o **Trivy** (`trivy config`, 02/12/2026). Nenhum alerta foi
ignorado em silêncio: cada um tem uma decisão.

| Regra | Onde | Alerta | Decisão |
|---|---|---|---|
| DS-0026 (baixa) | Dockerfile | sem `HEALTHCHECK` | **corrigido**: `HEALTHCHECK` em `/login/index.php` (contêiner local fica "healthy") |
| DS-0002 (alta) | Dockerfile | o processo principal roda como root | **evolução**: o Apache precisa abrir a porta 80 como root e baixa para `www-data` nos workers; rodar tudo sem root exige trocar a porta interna e ajustar compose, SG e `user_data` |
| AWS-0104 (crítica) | `sg-app` | saída irrestrita | **mantido por requisito da prova** ("`sg-app` … permite saída irrestrita", módulo `networking` do enunciado; D17). A restrição foi **implementada e testada como evolução** em 08/12/2026: saída só TCP 443 e 80 para a internet e 5432 só para o `sg-db`; apply com 23 recursos, Moodle instalado e logado, health-check verde no Actions (prints `e11b-*`). Código em `docs/processo/evolucoes/b6-sg-app-saida-restrita.patch` |
| AWS-0164 (alta, 2×) | subnets públicas | atribuem IP público | **aceito por design**: a EC2 pública é requisito do desafio; a 2ª subnet pública é reserva para um ALB |
| AWS-0077 (média) | RDS | backup de só 1 dia | **escolha de laboratório**: em produção, 7 dias ou mais |
| AWS-0177 (média) | RDS | sem proteção contra exclusão | **escolha de laboratório**: o `destroy` precisa funcionar no fim da sessão; em produção, `deletion_protection = true` |
| AWS-0176 (média) | RDS | sem autenticação IAM | **limitação do Lab**: exige roles IAM, bloqueadas no Learner Lab |
| AWS-0133 (baixa) | RDS | sem Performance Insights | **evolução** |
| AWS-0178 (média) | VPC | sem VPC Flow Logs | **evolução** (destino S3 ou CloudWatch, com custo) |

A revisão manual encontrou e corrigiu outros quatro pontos: `validation` em `repo_ref`, `repo_url` e `compose_version`
(interpolados no `user_data.sh`, um nome de branch com `";comando;"` viraria comando no boot); o input do
`health-check.yml` passa por variável de ambiente e é validado como URL (antes ia direto ao `run:`); as actions de
todos os workflows e a imagem do hadolint estão fixadas por SHA/digest; o compose local publica a porta só em
`127.0.0.1`.

## Escalabilidade

**Limitações atuais (assumidas pelo ambiente Learner Lab):** uma única EC2 numa única AZ (ponto único de falha);
`t3.micro` com 1 GiB de RAM, que atende poucos usuários simultâneos; `moodledata` em volume Docker local, que não
se compartilha entre instâncias; RDS Single-AZ `db.t3.micro`; sessão do Lab de cerca de 4 horas, com a infraestrutura
destruída ao fim. **O `wwwroot` é gravado com o DNS público do primeiro boot:** quando a sessão do Lab termina, a EC2 é
parada e, ao voltar, recebe outro IP e outro DNS, e o Moodle passa a redirecionar para o endereço antigo. Por isso o
`apply`, os testes e as capturas acontecem na mesma sessão, terminando com `terraform destroy`. Em produção, um Elastic IP
ou um ALB com domínio próprio resolve isso.

**Como escalar em produção:**

| Camada | Hoje | Produção | Mudança no Terraform |
|---|---|---|---|
| Entrada | IP público da EC2 | Application Load Balancer nas 2 subnets públicas + HTTPS | novo `aws_lb` + `aws_lb_target_group` + listener; `sg-app` passa a aceitar a 80 só do SG do ALB |
| Aplicação | 1 EC2 | Auto Scaling Group (mínimo 2, em 2 AZs) a partir de um Launch Template com o mesmo `user_data` | `aws_launch_template` + `aws_autoscaling_group` no lugar de `aws_instance`; EC2 em subnets privadas + NAT |
| Arquivos (`moodledata`) | volume Docker | Amazon EFS montado em todas as instâncias | novo módulo `storage` (`aws_efs_file_system` + mount targets) |
| Sessões/cache | arquivos locais | ElastiCache Redis (o Moodle suporta Redis para sessão e MUC) | novo `aws_elasticache_cluster` |
| Banco | Single-AZ `db.t3.micro` | Multi-AZ, classe `db.t3.medium`+ e réplica de leitura para relatórios | `multi_az = true`, `instance_class` por variável, `aws_db_instance` réplica |
| Imagem | build no boot | imagem publicada no Amazon ECR por pipeline (Aula 09) | `user_data` faz `docker pull` em vez de `build`; boot muito mais rápido |

**Pipeline de CI/CD.** O `terraform-plan.yml` roda o plan em PR para `main`, em push nas branches `feature/**` e
manualmente; publica o plan como comentário na PR e falha se o plan der erro. Em produção, o passo seguinte seria
autenticar por OIDC em vez de secrets, separar uma role só de leitura (plan) de uma role protegida (apply) e exigir
aprovação num GitHub Environment antes de qualquer `apply`.

O código já está preparado para parte disso: os módulos recebem tamanhos por variável, as 2 subnets públicas já
existem e o DB Subnet Group já cobre 2 AZs.

## Custo Estimado

O ambiente real é o **AWS Academy Learner Lab**, que tem um orçamento fixo de **US$ 50** por aluno: os recursos são
cobrados desse crédito e, quando ele acaba, a conta do Lab para. Por isso a estimativa é feita em duas visões: o
custo mensal em uso contínuo (referência de produção, como pede o template) e o consumo do orçamento do Lab.

Preços públicos On-Demand de `us-east-1` (Linux), uso contínuo de 730 h/mês:

| Serviço | Tipo/Configuração | Custo estimado (USD/mês) |
|---|---|---|
| EC2 | `t3.micro`, On-Demand, 730h (US$ 0,0104/h) | 7,59 |
| RDS PostgreSQL | `db.t3.micro`, Single-AZ, 730h (US$ 0,018/h) | 13,14 |
| Armazenamento RDS | 20 GB gp3 (US$ 0,115/GB-mês) | 2,30 |
| Armazenamento EBS (EC2) | 20 GB gp3 (US$ 0,08/GB-mês) | 1,60 |
| IPv4 público | 1 endereço (US$ 0,005/h, cobrado desde fev/2024) | 3,65 |
| VPC, subnets, IGW, route tables, security groups | sem cobrança pelo recurso em si | 0,00 |
| Transferência de dados | 10 GB de saída (dentro dos 100 GB/mês gratuitos); EC2 e RDS na mesma AZ, sem tráfego inter-AZ | 0,00 |
| Backup do RDS | até 20 GB (gratuito até o tamanho do banco) | 0,00 |
| **Total estimado** | | **28,28** |

**Consumo do orçamento do Learner Lab (US$ 50):**

| Cenário | Custo | % do orçamento |
|---|---|---|
| Por hora (computação + IPv4 + armazenamento rateado: 0,0104 + 0,018 + 0,005 + 3,90/730) | ≈ US$ 0,039/h | 0,08% |
| Uma sessão de 4 h, seguida de `terraform destroy` | ≈ US$ 0,16 | 0,3% |
| Dez sessões de 4 h (desenvolvimento + evidências + apresentação) | ≈ US$ 1,55 | 3,1% |
| Esquecer tudo ligado por 30 dias | ≈ US$ 28,28 | **56,6%** |
| O mesmo, com um NAT Gateway (não usado: US$ 0,045/h = 32,85/mês) | ≈ US$ 61,13 | **acima do orçamento** |

A conclusão de engenharia é que o risco financeiro não está no tamanho dos recursos, e sim em **esquecê-los ligados**.
Por isso o fluxo de trabalho termina sempre com `terraform destroy`, e o NAT Gateway foi descartado: sozinho, ele
consumiria mais do orçamento do que todo o resto junto.

> Referência de preços: [AWS Pricing Calculator](https://calculator.aws/) e as páginas de preço do EC2 e do RDS
> (`us-east-1`). Os valores unitários acima são os preços públicos On-Demand; o consumo real é acompanhado no painel
> do Learner Lab ("Used $ of $50"). A estimativa usa os valores conhecidos do Learner Lab, como o enunciado permite; por
> decisão registrada (D06 em `docs/processo/relatorio-claude.md`), não foi gerado link compartilhável da calculadora.

---

## Governança de Dados (LGPD)

O Moodle armazena **dados pessoais** de alunos e professores: nome, e-mail, notas, frequência, mensagens e logs de
acesso. Pela LGPD (Lei 13.709/2018), notas e histórico acadêmico exigem cuidado de confidencialidade.

| Aspecto | Decisão neste projeto |
|---|---|
| Classificação | `DataClassification = confidencial-dados-pessoais` (tag em todos os recursos) |
| Dados permitidos | **somente fictícios**: o tráfego é HTTP sem TLS e o ambiente é de laboratório |
| Onde ficam | RDS (dados estruturados, criptografado) e volume `moodledata` na EC2 (arquivos, EBS criptografado) |
| Quem acessa | rede: só o `sg-app` alcança o banco; aplicação: perfis do Moodle; infraestrutura: só a conta individual do Lab |
| Retenção | backup automático de 1 dia; tudo é eliminado no `terraform destroy` ao fim da sessão (sem snapshot final) |
| Minimização | nenhum dado de produção é copiado para o ambiente local nem para a nuvem |
| Evolução | TLS obrigatório, política de retenção por curso, logs de auditoria (CloudTrail) e criptografia com chave KMS própria |

## Rastreabilidade (requisito → implementação → verificação)

| Requisito do enunciado | Onde está | Como é verificado |
|---|---|---|
| VPC + 2 públicas + 2 privadas em AZs diferentes | `terraform/modules/networking` | `terraform plan`; Spec do Kiro (`.kiro/specs/networking/`) |
| IGW + route table pública | `modules/networking` | `terraform plan` |
| `sg-app` (80, 22 restrito) e `sg-db` (5432 só do `sg-app`) | `modules/networking` | `plan` + revisão (parecer V03) |
| EC2 `t3.micro` + `LabInstanceProfile` + `user_data.sh` | `modules/compute` | `plan`; `bash -n`; health-check após o `apply` |
| Outputs `public_ip`, `public_dns` | `modules/compute/outputs.tf` | `terraform output` |
| RDS PG 15 privado, subnet group 2 AZs, credenciais por variável | `modules/database` | `plan` + varredura de segredos antes do commit |
| `fmt`, `validate`, `plan` sem erros | raiz `terraform/` | `terraform fmt -check`, `validate` e `plan` locais + workflow `terraform-plan.yml` (runs verdes no Actions) |
| `.gitignore` e nenhuma credencial | raiz | `pytest` (`test_gitignore_patterns.py`, `test_compose_no_hardcoded_creds.py`) |

## Histórico de versões

| Versão | Data | Mudança |
|---|---|---|
| 1.0 | 02/12/2026 | Primeira versão (etapa E1), antes da implementação dos módulos |
| 1.1 | 02/12/2026 | Ajustes do parecer V01: AZ do RDS fixada, extensão `pgsql`, outputs da raiz, VPC no custo, orçamento do Learner Lab, premissas do IMDS e do `git clone` |
| 1.2 | 02/12/2026 | E4: parameter group com `rds.force_ssl = 1`, backup e janelas definidos, validação das credenciais |
| 1.3 | 02/12/2026 | E5: passos reais do `user_data.sh` (Compose com SHA-256, build + `--no-build`, verificação final), validação das senhas para o `.env`, output `moodle_url`, risco do binário baixado |
| 1.4 | 02/12/2026 | Ajustes do parecer V03: `PGSSLMODE=require`, `--chmod=2770`, verificação final com `Host` e HTTP 200, volumes renomeados, limitação do `wwwroot` entre sessões do Lab, risco das senhas no argv |
| 1.5 | 02/12/2026 | E8: workflow `terraform-plan.yml`; OIDC documentado como evolução e risco residual dos secrets |
| 1.6 | 02/12/2026 | E11 (parecer V04 e revisão de segurança): tags de governança no código, secrets do CI descritos corretamente, gatilho de push, resultados do apply, seção "Varredura de segurança (Trivy)", D06 citada no custo |
| 1.7 | 08/12/2026 | Parecer V05: saída irrestrita do `sg-app` mantida por requisito da prova (D17); restrição de saída registrada como evolução testada (AWS-0104) |
