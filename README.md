# Moodle Docker AWS Challenge — solução

Solução do desafio **Moodle Docker AWS Challenge** (DevOps 2026.2 — UniFAAT, Prova P2): o Moodle 4.1 roda localmente
com Docker Compose e é implantado na AWS (Learner Lab) com Terraform — VPC com subnets públicas e privadas, EC2 que
sobe o Moodle no boot e RDS PostgreSQL 15 privado — com o `terraform plan` automatizado no GitHub Actions.

| Documento | Conteúdo |
|---|---|
| [`docs/architecture-design.md`](docs/architecture-design.md) | **Desenho técnico da solução**: diagrama, decisões, componentes, segurança, escalabilidade, custo, LGPD |
| [`CHALLENGE.md`](CHALLENGE.md) | Enunciado original do desafio (template) |
| [`.kiro/specs/networking/`](.kiro/specs/networking/) | Spec do Kiro do módulo `networking` (requisitos, design e tarefas, com ajustes manuais documentados) |
| [`docs/img/evidencias/`](docs/img/evidencias/) | Evidências: Moodle local e na AWS, console da AWS, GitHub Actions, Kiro |
| [`docs/processo/`](docs/processo/) | Plano, relatórios de transparência (prompts, erros, decisões) e pareceres de revisão |


## Pré-requisitos

| Ferramenta | Versão mínima | Observação |
|---|---|---|
| [Docker Engine](https://docs.docker.com/get-docker/) | 24.x | Inclui o Docker Compose v2 (`docker compose`). No WSL com Docker Desktop, o comando pode ser `docker.exe` |
| [Terraform](https://developer.hashicorp.com/terraform/install) | 1.5+ | Provider AWS `~> 5.0` (validado com Terraform 1.16) |
| [AWS CLI](https://aws.amazon.com/cli/) | 2.x | Para as credenciais temporárias do Learner Lab |
| [Git](https://git-scm.com/) | 2.x | — |
| [Python](https://www.python.org/) | 3.8+ | Para os testes (`pytest`, `hypothesis`, `pyyaml`) |
| Conta AWS Academy Learner Lab | — | Região `us-east-1`; credenciais expiram em ~4 h; orçamento de US$ 50 |

> O Learner Lab não permite criar IAM, Route 53, ACM nem CloudFront. A EC2 usa o perfil pré-existente
> `LabInstanceProfile`, e a URL do Moodle é o DNS público da EC2. Detalhes em
> [`docs/aws-learn-lab-setup.md`](docs/aws-learn-lab-setup.md).


## Estrutura do Repositório

```
.
├── .github/workflows/
│   ├── terraform-plan.yml       # plan em PR (comentário), push em feature/** e manual
│   ├── terraform-validate.yml   # fmt -check + validate
│   ├── docker-lint.yml          # hadolint no Dockerfile + compose config
│   └── health-check.yml         # health-check manual contra uma URL
├── .kiro/specs/networking/      # Spec do Kiro (requirements, design, tasks)
├── .agents/tasks/               # relatório do Kiro Workflow "investigate"
├── docker/
│   ├── Dockerfile               # Moodle 4.1 + PHP 8.1 (inclui pgsql e pdo_pgsql)
│   ├── docker-compose.yml       # ambiente local: Moodle + PostgreSQL 15
│   ├── docker-compose.aws.yml   # EC2: só o Moodle (o banco é o RDS)
│   └── .env.example             # variáveis documentadas (copie para .env)
├── terraform/
│   ├── versions.tf · main.tf · variables.tf · outputs.tf · terraform.tfvars.example
│   └── modules/
│       ├── networking/          # VPC, 2 públicas + 2 privadas, IGW, route tables, sg-app, sg-db
│       ├── database/            # RDS PostgreSQL 15 privado, subnet group, parameter group (SSL)
│       └── compute/             # EC2 t3.micro + user_data.sh (Docker → Moodle no boot)
├── docs/
│   ├── architecture-design.md   # desenho técnico da solução (entrega)
│   ├── diagrama/arquitetura.py  # diagrama como código (gera docs/img/arquitetura-aws.png)
│   ├── img/evidencias/          # prints das evidências
│   ├── processo/                # plano, relatórios e pareceres
│   └── …                        # guias do template (terraform-guide, troubleshooting etc.)
├── scripts/health-check.sh      # verificação HTTP do Moodle
└── tests/                       # testes de estrutura (pytest + Hypothesis)
```


## Ambiente Docker Local

```bash
cd docker

# 1. Variáveis: copie o exemplo e troque TODAS as senhas (o .env é ignorado pelo Git)
cp .env.example .env
#    POSTGRES_PASSWORD e MOODLE_DATABASE_PASSWORD devem ser iguais

# 2. Suba o PostgreSQL e o Moodle
docker compose up -d --build
docker compose ps                     # db e moodle "healthy", porta 127.0.0.1:8080->80

# 3. Instale o Moodle (a imagem não gera o config.php sozinha). Opção A — linha de comando,
#    o mesmo método usado na EC2; as senhas vêm do ambiente do contêiner (.env):
docker compose exec -u www-data moodle sh -c 'php /var/www/html/admin/cli/install.php \
  --non-interactive --agree-license --lang=en --wwwroot=http://localhost:8080 \
  --dataroot=/var/moodledata --chmod=2770 --dbtype=pgsql \
  --dbhost="$MOODLE_DATABASE_HOST" --dbport="$MOODLE_DATABASE_PORT_NUMBER" \
  --dbname="$MOODLE_DATABASE_NAME" --dbuser="$MOODLE_DATABASE_USER" --dbpass="$MOODLE_DATABASE_PASSWORD" \
  --fullname="$MOODLE_SITE_NAME" --shortname=moodle \
  --adminuser="$MOODLE_USERNAME" --adminpass="$MOODLE_PASSWORD" --adminemail=admin@example.com'
#    Opção B — instalador web em http://localhost:8080 (host do banco: db; demais dados do .env)

# 4. Acesse http://localhost:8080 e entre como o usuário MOODLE_USERNAME do .env
```

A porta é publicada só em `127.0.0.1` (o Moodle local não fica exposto à rede) e o Dockerfile tem `HEALTHCHECK`.
Volumes nomeados: `db_data` (PostgreSQL), `moodle_code` (código em `/var/www/html`) e `moodle_data`
(arquivos em `/var/moodledata`). Os dados persistem a `docker compose restart`; `docker compose down -v` apaga tudo.

```bash
docker compose logs -f moodle   # logs do Moodle
docker compose down             # para e remove os contêineres (mantém os volumes)
```

### Health Check

```bash
./scripts/health-check.sh http://localhost:8080
./scripts/health-check.sh "$(terraform -chdir=terraform output -raw moodle_url)"   # na AWS
```

O script confere HTTP 200 na raiz e em `/login/index.php` e a palavra `Moodle` na resposta, com até 3 tentativas;
`exit 0` = saudável, `exit 1` = falhou (com diagnóstico).


## Infraestrutura AWS com Terraform

| Módulo | O que cria |
|---|---|
| `networking` | VPC `10.0.0.0/16`; subnets públicas `10.0.1.0/24` e `10.0.2.0/24` e privadas `10.0.101.0/24` e `10.0.102.0/24` em 2 AZs; Internet Gateway; route table pública (`0.0.0.0/0 → IGW`) e privada (só rota local); `sg-app` (80 público, 22 só de um IP `/32`, opcional) e `sg-db` (5432 só do `sg-app`, sem egress) |
| `database` | RDS PostgreSQL 15 `db.t3.micro`, 20 GB gp3 cifrado, `publicly_accessible = false`, Single-AZ na AZ da EC2, DB Subnet Group nas 2 privadas, parameter group com `rds.force_ssl = 1`, backup de 1 dia |
| `compute` | EC2 `t3.micro` Amazon Linux 2023, `iam_instance_profile = "LabInstanceProfile"`, IMDSv2 obrigatório, disco cifrado, `user_data.sh` que instala Docker + Compose v2, clona este repositório, gera o `.env` (chmod 600), sobe o Moodle e o instala no RDS |

### 1. Credenciais do Learner Lab

No AWS Academy: **Start Lab** → **AWS Details** → **AWS CLI: Show**. Cole o bloco em `~/.aws/credentials` (perfil
`[default]`) num terminal seu e confira com `aws sts get-caller-identity`. Nunca versione esse arquivo.

### 2. Variáveis

```bash
cp terraform/terraform.tfvars.example terraform/terraform.tfvars   # ignorado pelo Git
```

Preencha `db_username`, `db_password` e `moodle_admin_password` (as `validation` explicam as regras). Até o merge na
`main`, use `repo_ref = "feature/terraform-aws"`: a EC2 clona essa branch no boot. O repositório precisa ser público.

### 3. Validar, planejar e aplicar

```bash
cd terraform
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan            # esperado: 18 to add, 0 to change, 0 to destroy
terraform apply           # o RDS leva ~9 min; a EC2 sobe o Moodle em mais ~15-20 min (build da imagem)
```

### 4. Obter a URL pública do Moodle

```bash
terraform output moodle_url          # http://ec2-x-x-x-x.compute-1.amazonaws.com
terraform output public_dns
../scripts/health-check.sh "$(terraform output -raw moodle_url)"
```

O administrador é `moodle_admin_user` (padrão `admin`), com a senha do seu `terraform.tfvars`. O andamento do boot
fica em `/var/log/moodle-bootstrap.log` na EC2; a saída do cloud-init aparece em **EC2 → Actions → Monitor and
troubleshoot → Get system log**.

### 5. Destruir ao fim da sessão

```bash
terraform destroy
```

Faça `apply`, testes e prints **na mesma sessão do Lab**: ao reiniciar a sessão, a EC2 recebe outro DNS público e o
Moodle (cujo `wwwroot` foi gravado no primeiro boot) deixa de responder pelo endereço novo. O `terraform.tfstate`
guarda as senhas em texto: ele é ignorado pelo Git; apague-o depois do `destroy`.


## CI/CD

| Workflow | Gatilho | O que faz |
|---|---|---|
| [`terraform-plan.yml`](.github/workflows/terraform-plan.yml) | `pull_request` para `main`, `push` em `feature/**`, `workflow_dispatch` | credenciais do Lab (`AWS_ACCESS_KEY_ID`, `AWS_SECRET_ACCESS_KEY`, `AWS_SESSION_TOKEN`), `init`, `validate`, `plan -no-color`; publica o plan como comentário na PR e falha se o plan der erro |
| [`terraform-validate.yml`](.github/workflows/terraform-validate.yml) | `push`/`pull_request` em `main`, `workflow_dispatch` | `terraform fmt -check` e `terraform validate` |
| [`docker-lint.yml`](.github/workflows/docker-lint.yml) | `push`/`pull_request` em `docker/**`, `workflow_dispatch` | `hadolint` no Dockerfile e `docker compose config` |
| [`health-check.yml`](.github/workflows/health-check.yml) | `workflow_dispatch` (input `moodle_url`) | roda o `health-check.sh` contra a URL informada |

Os secrets ficam em **Settings → Secrets and variables → Actions** e precisam ser atualizados a cada sessão do Lab.
As senhas do banco e do admin não são secrets: o workflow gera valores descartáveis só para o plan.


## Documentação

| Documento | Descrição |
|---|---|
| [`docs/architecture-design.md`](docs/architecture-design.md) | Desenho técnico da solução (entrega obrigatória) |
| [`docs/architecture.md`](docs/architecture.md) | Arquitetura de referência do template |
| [`docs/aws-learn-lab-setup.md`](docs/aws-learn-lab-setup.md) | Credenciais e limitações do Learner Lab |
| [`docs/terraform-guide.md`](docs/terraform-guide.md) | Comandos Terraform (`init`, `plan`, `apply`, `destroy`) |
| [`docs/troubleshooting.md`](docs/troubleshooting.md) | Problemas comuns e soluções |
| [`docs/security-practices.md`](docs/security-practices.md) | Boas práticas de segurança |
| [`docs/evaluation-rubric.md`](docs/evaluation-rubric.md) | Rubrica do template |


## Testes

```bash
pip install pytest hypothesis pyyaml
pytest tests/ -v          # 65 testes, sem acesso à AWS
```

Cobrem: extensões PHP do Dockerfile, ausência de credenciais no `docker-compose.yml`, padrões do `.gitignore`,
estrutura dos módulos Terraform, comentários `# TODO:` nos arquivos de configuração, nomes dos steps dos workflows,
seções do template de arquitetura e o `health-check.sh`.


## Avaliação

Rubrica do template em [`docs/evaluation-rubric.md`](docs/evaluation-rubric.md). Critério eliminatório: a presença de
[`docs/architecture-design.md`](docs/architecture-design.md).
