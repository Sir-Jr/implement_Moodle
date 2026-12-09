# Relatório da sessão Claude — Prova P2 (parte prática)

> Registro de transparência: prompts **literais** de Sirlande, erros (meus, das ferramentas e do
> ambiente), decisões e pareceres. Nada aqui é resumido ou reescrito depois. Dados sensíveis
> (chaves, número de conta, senhas, IP pessoal) nunca entram neste arquivo.
>
> Ferramenta: Claude Code (Opus 5.5), sessão principal (autora/arquiteta) + agente revisor em segundo plano.
> Horários em BRT (UTC−3).

## Prompts de Sirlande

### P01 — 02/12/2026

```text
1 - sincronize esse ambiente
2- Hoje vamos começar a prova, mas antes vamos criar um plano, quero orquestrar com dois agentes diferentes, aqui com o claude e com o kiro, o kiro possui créditos limitados que acabam mais rápido, precisamos desenvolver um plano para gastar menos tokens com bons prompts, e o que puder ser feito pelo claude ao invés do kiro vai ser bom para o desenvolvimento durante a prova. O claude vai escrever arquivos, desenvolver a arquitetura, rodar testes, avaliar e aprovar. O kiro vai colocar em ação o projeto, rodar os testes e todo o processo do workflow vai passar por ele, existe uma parte das especificações da prova que são os "requisitos kiro" avalie essa parte. a arquitetura.md vai ser extremamente importante nessa avaliação.
3- vamos usar o nosso agente revisor para avaliar cada evolução da prova, aquele que está em segundom plano no planejamento de processo leve. todo erro que acontecer durante a produção da prova deve ser relatado em um arquivo de relatório, junto com todos os prompts que eu utilizar nessa sessão,relate tudo para manter transparencia e honestidade durante nosso trabalho. O mesmo vai servir na sessão com o kiro. 
4- gosto de trabalhar em etapas, desenvolver o projeto em pequenas partes, testar, avaliar e aprovar. gosto de tabelas de recomendações, vamos ir além do que se pede nessa prova, se necessário usar conceitos diferentes de boas práticas de segurança, governança de dados, engenharia de software, e integridade.
```

**O que foi feito:** sincronizei o repositório da disciplina (`main` avançou 202 commits até `upstream/main`
e foi enviada ao fork; a branch `entregas/aula-11/6325269` avançou até o origin). O fork do
`implement_Moodle` já estava igual ao upstream. Li o enunciado da prova, o `CHALLENGE.md`, a rubrica,
o template de arquitetura, os testes e o workflow stub. Escrevi `docs/processo/plano-prova.md`,
este relatório e `docs/processo/relatorio-kiro.md`. Nada foi commitado.

### P02 — 02/12/2026

```text
sobre as ocorrências: você tem a permissão de executar o comando de inicialização do docker via terminal, em breve eu atualizo o Token do lab da AWS, e os as duas tecnologias necessárias pode baixar nessa sessão.
```

**O que foi feito:** iniciei o Docker Desktop pelo terminal (daemon 29.5.3 respondendo). Instalei `pytest`,
`hypothesis`, `pyyaml` e `diagrams` com `pip --target ~/.local/share/moodle-p2-pylib` (fora do repositório).
Linha de base: `pytest` do template com **63 passed**. O `graphviz` não pôde ser instalado por mim (O08).

### P03 — 02/12/2026

```text
aprovo 1 e 2, me mande a tabela da sessão 5 para eu avaliar
```

**O que foi feito:** registradas as decisões D02 e D03; reenviei a tabela da seção 5 do plano para avaliação.

### P04 — 02/12/2026

```text
aprovo o plano, e eu já rodei a opção A, verifique
```

**O que foi feito:** conferi o graphviz (`dot` 14.1.2) e gerei um diagrama de teste com a biblioteca
`diagrams` (ícones AWS). Fechei a E0: `.checar-permitidos` com os 6 exemplos fictícios do template,
link corrigido em `docs/architecture.md`, hook `pre-commit` do `checar.sh` instalado, `terraform init`
refeito do zero (`validate` ok). Plano marcado como aprovado (D04).

### P05 — 02/12/2026

```text
aprovo os três commits, faça o push e comece a E1, anote essa regra em sua memória: PR é proibido até um dia antes da prova, e deve ter a minha permissão. Se eu pedir para abrir PR antes do dia determinado que é dia 09/12, você não vai permitir.
```

**O que foi feito:** regra gravada na memória persistente (D05). Três commits da E0 e push da branch
`feature/terraform-aws` para o fork. Início da E1.

### P06 — 02/12/2026

```text
vamos usar o lab da AWS academy, e lá já tem um limite que podemos gastar que é 50 doláres
```

**O que foi feito:** decisão D06. O enunciado da prova permite estimar o custo com a AWS Pricing Calculator **ou**
com "os valores conhecidos do Learner Lab"; a seção de custo passa a usar o orçamento de US$ 50 do Lab como
referência (custo por hora e por sessão, quanto do orçamento cada cenário consome). Alteração aplicada junto com o
parecer V01, para não mexer no arquivo enquanto a revisora o lê.

### P07 — 02/12/2026

```text
quando precisar das novas credenciais do Lab você me avisa
```

**O que foi feito:** combinado registrado. As credenciais só são necessárias a partir da E6 (`terraform plan` real);
as etapas E1–E5 usam só `fmt`/`validate`, que não acessam a AWS. Aviso antes da E6, já com o passo a passo.

### P08 — 02/12/2026

```text
aceito o V01, pode fazer os commits da E1
```

**O que foi feito:** V01 fechado como "aceito". Commits da E1: documento de arquitetura + diagrama e registro do
processo; o commit do Dockerfile (`pgsql`) só depois de o build passar.

### P09 — 02/12/2026

```text
acabei de instalar o painel do kiro, está como kiro Crew, é melhor configurar ele antes de iniciar com o prompt? ele está padrão, ele tem outros modelos [Image #1]. Onde fica a opção de ativar o modo spec?
```

(Image #1: tela inicial do Kiro Crew com o seletor de modelos aberto — auto 1,0x, Claude Sonnet 4.5 1,3x, Claude Haiku 4.5
0,4x, Deepseek v3.2 0,25x, MiniMax M2.5 0,25x; botão "Escolher modo de…"; permissão "Normal"; pasta "workspace"; aviso
"Sob carga: novos agentes aguard…".)

**O que foi feito:** orientação de configuração (O16, D07). Não conheço a interface do Kiro Crew; o que não pude
confirmar foi dito como hipótese.

### P10 — 02/12/2026

```text
cometi um erro, instalei o painel errado, o professor especifica qual kiro é o adequado para a prova?
```

**O que foi feito:** busca nos materiais da disciplina. O professor indica o **Kiro IDE** de https://kiro.dev/
(README da disciplina: "Kiro IDE"; Aula 02 e Aula 07: download em kiro.dev, docs do modo Spec em kiro.dev/docs/specs/).
A sessão Spec é aberta por **New Session → tipo Spec** (`aula-02/laboratorio-parte2.md`, Passo 2.1).

### P11 — 02/12/2026

```text
abri a pasta do projeto no kiro, o restante eu mantive no padrão, o modo spec é o quick spec ou spec?
```

**O que foi feito:** recomendação D07 — usar **Spec** (o enunciado pede "as três seções geradas pelo fluxo padrão
do Kiro"). Não conheço o detalhe do "Quick Spec"; declarei isso.

### P12 — 02/12/2026

```text
[Image #2]
```

(Image #2: Kiro IDE com a pasta `implement_Moodle` aberta; painel "New Session" com os agentes Spec, Plan, Bug Fix
("Structured bug-fix workflow: investigate…") e Quick Spec; modelo Auto, "Default", "Supervised"; barra de status com
"Restricted Mode", "Sandbox: Off" e "Kiro Free 0.15 / 50".)

**O que foi feito:** orientação final antes do K01: confiar na pasta (sair do Restricted Mode), escolher o agente
**Spec**, manter Supervised. Registrado que o orçamento do Kiro é de **50 créditos** (0,15 usados). Achado útil para a
E9: o agente **Bug Fix** descreve um fluxo "investigate", que corresponde ao workflow `investigate` citado no enunciado.

### P13 — 02/12/2026

```text
combinado, qual o prompt para inicar?
```

**O que foi feito:** reenviei o K01 (texto idêntico ao de `relatorio-kiro.md`). Saldo do Kiro antes do K01: 0,15 / 50.

### P14 — 02/12/2026

```text
ele trouxe essa tabela de decisão [Image #3]
```

(Image #3: "Input required — Is this a new feature or a bugfix?" com as opções Build a Feature (Recommended), Fix a Bug e
Quick Spec ("Auto-generate requirements and design without review").)

**O que foi feito:** recomendei **Build a Feature** — o módulo ainda não existe (é funcionalidade nova) e é o fluxo
com revisão por fase; Quick Spec pula a revisão, contra D07.

### P15 — 02/12/2026

```text
[Image #4]
```

(Image #4: "What do you want to start with?" — Requirements (Recommended) ou Technical Design.)

**O que foi feito:** recomendei **Requirements**: é a ordem do fluxo padrão (Requirements → Design → Tasks) e a ordem
das seções que o enunciado pede.

### P16 — 02/12/2026

```text
os requirements ficaram prontos, verifique o arquivo
```

**O que foi feito:** li `.kiro/specs/networking/`: além de `requirements.md`, o Kiro já havia gerado `design.md` e
`tasks.md` (8 tarefas, nenhuma concluída) e `.config.kiro` (`workflowType: requirements-first`, `specType: feature`).
Leitura própria + parecer V02 da revisora disparado em segundo plano.

### P17 — 02/12/2026

```text
as informações: O kiro encerrou as tarefas sem executar, e o saldo de créditos está 9.5
```

**O que foi feito:** registrado o custo do K01. Interpretação (a confirmar): o contador do Kiro mostra uso/limite
("0.15 / 50" antes), então "9.5" = 9,5 usados → a Spec custou ≈ **9,35 créditos** (≈ 19% do total). Replanejamento do
orçamento do Kiro (D08).

### P18 — 02/12/2026

```text
quando for necessário executar uma parte com outro modelo você me avisa com antecedência: [Image #5]
```

(Image #5: Kiro IDE após o K01 — resumo do agente, "Est. Credits Used: 9.33", "Elapsed time: 16m 13s", contador
"Kiro Free 9.5 / 50"; painel "1 file changed" com "View changes" e "Revert changes (1)" sobre o `tasks.md`.)

**O que foi feito:** regra D09 gravada na memória persistente. Confirmado o custo do K01 (9,33 créditos; O18). Alertei
para **não** usar "Revert changes" nem salvar o `tasks.md` aberto no Kiro, que sobrescreveriam os ajustes manuais.
Ajustes manuais da Spec aplicados a partir do V02 (12 itens, todos aplicados) e validation do SSH testada.

### P19 — 02/12/2026

```text
aceito o V02, confirmo o orçamento, pode fazer os commits
```

**O que foi feito:** V02 fechado como "aceito"; D08 confirmado. Commits da E2 em duas camadas: a Spec **original** do
Kiro e, em seguida, os ajustes manuais — o diff do Git mostra exatamente o que foi mudado à mão.

### P20 — 02/12/2026

```text
pode fazer o commit da tarefa 1
```

**O que foi feito:** E3 iniciada. Tarefa 1 da Spec (validation `/32` do `ssh_allowed_cidr`) implementada pelo Claude e
commitada antes do K02, para a mudança do Kiro (tarefa 2) ficar isolada no diff seguinte. TODO obsoleto do
`variables.tf` atualizado. K02 escrito (modelo Haiku 4.5, aviso D09).

### P21 — 02/12/2026

```text
mandei esse prompt, em breve eu chamo sua verificação [Image #6]
```

(Image #6: texto do K02 enviado no chat do Kiro, com "Abra .kiro/specs/networking/tasks.md," acrescentado no início.)

**O que foi feito:** texto efetivamente enviado registrado literalmente em `relatorio-kiro.md`. Aguardando o fim do K02.

### P22 — 02/12/2026

```text
o kiro terminou, verifique o main.tf, saldo 9.67
```

**O que foi feito:** verifiquei: `terraform/modules/networking/main.tf` **sem nenhuma alteração** (mtime 14:18, antes do
K02; `git diff` vazio; nenhuma outra cópia do projeto no Windows). K02 custou 0,17 crédito (9,50 → 9,67). Pedi o print
da resposta do Kiro e preparei um prompt corrigido (O19).

### P23 — 02/12/2026

```text
[Image #7]
```

(Image #7: resposta do Kiro ao K02 — "1 tool call" de leitura do tasks.md, "1 tool call" de leitura do main.tf e um bloco
`diff` com o data source `aws_availability_zones` e o `aws_vpc.main` (tag `Name = "moodle-challenge-vpc"` literal),
sem nenhuma ferramenta de escrita; "Est. Credits Used: 0.16"; modelo Claude Haiku 4.5; contador 9.67 / 50.)

**O que foi feito:** causa do O19 confirmada — **erro meu de prompt**. Prompt K02b corrigido, pedindo gravação explícita
e o nome com `var.project_name` (a Spec ajustada no V02 exige isso; o diff exibido usava o nome literal).

### P24 — 02/12/2026

```text
mandei o prompt, resposta: [Image #8]
```

(Image #8: resposta do Kiro ao K02b — duas "tool call" e a mensagem "Não possuo uma ferramenta de escrita direta de
arquivo compatível com Windows/WSL em meu toolset atual. Deixo o código para você aplicar manualmente"; bloco `hcl` com o
`main.tf` completo da tarefa 2, já com `Name = "${var.project_name}-vpc"`; "Est. Credits Used: 0.19"; Claude Haiku 4.5.)

**O que foi feito:** O20 registrado. Recomendação: Sirlande cola o código gerado pelo Kiro no `main.tf` pelo editor do
próprio Kiro (sem novo prompt, sem crédito); eu verifico e o relatório diz que a aplicação foi manual.

### P25 — 02/12/2026

```text
pronto, [Image #9], verifique
```

(Image #9: Sirlande enviou ao Kiro, com o modelo **Auto**, o texto "tente fazer novamente, se a limitação persistir eu
mesmo faço." (registrado como K02c em `relatorio-kiro.md`); o Kiro respondeu "3 tool calls — main.tf gravado com
sucesso", "Est. Credits Used: 0.41".)

**O que foi feito:** verifiquei o `networking/main.tf`: conteúdo fiel à tarefa 2 e à Spec (data source de AZs com
`state = "available"`, `aws_vpc.main` com `var.vpc_cidr`, DNS ligado, `Name = "${var.project_name}-vpc"`), TODOs
restantes mantidos. Defeitos de formato da gravação pelo Windows corrigidos (O21). `fmt`, `validate`, pytest (63) e
`checar.sh` ok. Tarefa 2 marcada `[x]`. Corrigido também um erro meu de tratamento (O22).

### P26 — 02/12/2026

```text
ok
```

**O que foi feito:** commit da tarefa 2; início das tarefas 3 a 8 pelo Claude.

**Continuação da P26:** tarefas 3–8 implementadas pelo Claude no `networking` (subnets com `cidrsubnet`, IGW, RT pública
e privada com associações, `sg-app` com 80 + SSH `dynamic` + egress, `sg-db` com 5432 só do `sg-app` e `egress = []`,
5 outputs, `module "networking"` ligado na raiz; `ssh_allowed_cidr` da raiz com `default = ""`). Descrições dos SGs sem
acento (a AWS só aceita ASCII nesse campo). Verificações: `fmt`, `validate` (raiz e módulo), pytest 63, nenhum
`aws_iam_*`, nenhum `cidr_blocks` no `sg-db`, RT privada sem `0.0.0.0/0`, ≥1 `# TODO:` por arquivo. Tarefas 3–8 `[x]`.

### P27 — 02/12/2026

```text
pode fazer o commit e seguir para a E4, saldo atual 10.64
```

**O que foi feito:** commit do módulo `networking` completo; início da E4 (`database`). Saldo do Kiro: 10,64 / 50.
A soma das estimativas exibidas pelo Kiro dava ≈ 10,08 (9,33 + 0,16 + 0,19 + 0,41 − arredondamentos); a diferença de
≈ 0,56 não tem causa conhecida (o contador real é a referência; as "Est. Credits Used" por resposta subestimam).

**Continuação da P27 (E4):** módulo `database` implementado pelo Claude: `aws_db_subnet_group` (2 privadas, com
`validation` ≥ 2), `aws_db_parameter_group` `postgres15` com `rds.force_ssl = 1` (R4), `aws_db_instance` PG 15
`db.t3.micro` 20 GB gp3 cifrado, privado, Single-AZ fixado na AZ da EC2 (novo output `availability_zones` no
networking), backup 1 dia + janelas (R11), `skip_final_snapshot`/`deletion_protection = false`; 6 outputs (usuário e
senha sensíveis). Raiz: `module "database"` ligado; `validation` de `db_name`, `db_username` e `db_password` com as
regras do RDS — testadas com `terraform console` (6 senhas e 4 usuários, recusas corretas). `architecture-design.md`
v1.2. **Limite honesto:** R4 e R11 só são confirmados no `apply` (o `plan` não consulta restrições do Learner Lab).

### P28 — 02/12/2026

```text
pode fazer o commit e seguir para a E5
```

**O que foi feito:** commit da E4; início da E5 (`compute`, `user_data.sh`, compose da AWS, outputs da raiz).

**Continuação da P28 (E5):** módulo `compute` implementado pelo Claude: `data "aws_ami"` AL2023 x86_64, `aws_key_pair`
condicional, `aws_instance` `t3.micro` (validation de tipos), `LabInstanceProfile`, disco gp3 20 GB cifrado, IMDSv2
obrigatório com hop limit 1, `user_data` por `templatefile` com `user_data_replace_on_change`; outputs `public_ip`,
`public_dns`, `instance_id`. Novo `terraform/modules/compute/user_data.sh` (swap, Docker, Compose v2 com SHA-256, clone,
`.env` 600, build, `up --no-build`, instalação CLI com senhas lidas do ambiente do contêiner, verificação final) e
`docker/docker-compose.aws.yml` (só o serviço `moodle`, porta 80). Raiz: `module "compute"`, 6 outputs (`moodle_url`,
`public_ip`, `public_dns`, `ec2_public_dns`, `rds_endpoint`, `vpc_id`), variáveis novas com `validation`
(13 casos testados com `terraform console`), `terraform.tfvars.example` reescrito, `architecture-design.md` v1.3.
Verificações: `fmt`, `validate`, pytest 65 (os testes passaram a cobrir os 2 arquivos novos), `bash -n`,
`shellcheck` no script **renderizado** com valores fictícios (0 avisos), `docker compose config` do compose da AWS.

### P29 — 02/12/2026

```text
aprovo o commit, em seguida vamos para a E6, vou iniciar o lab
```

**O que foi feito:** commit da E5. Instruções da E6 (credenciais do Lab sem passar pelo chat; `terraform.tfvars` com
senhas aleatórias geradas localmente e nunca exibidas; `ssh_allowed_cidr` de documentação no plan de evidência).

### P30 — 02/12/2026

```text
qual é o comando para editar e salvar no nano?
```

**O que foi feito:** instruções do nano (Ctrl+K, Ctrl+Shift+V, Ctrl+O, Ctrl+X), sem que as credenciais passem pelo chat.

### P31 — 02/12/2026

```text
credencial atualizada
```

**O que foi feito (E6):** `aws sts get-caller-identity` ok (identidade não exibida), região `us-east-1`. `terraform.tfvars`
gerado localmente com senhas aleatórias (24 e 20 caracteres), `chmod 600`, ignorado pelo Git, nunca exibido;
`ssh_allowed_cidr = 203.0.113.10/32` (RFC 5737) e `repo_ref = feature/terraform-aws`. **`terraform plan`: 18 to add,
0 to change, 0 to destroy** (sem `aws_key_pair`, pois a chave pública está vazia). Conferido no JSON do plano: `sg-app`
80 de `0.0.0.0/0` e 22 só de `203.0.113.10/32`; `sg-db` 5432 por SG e `egress = []`; RDS PG 15 `db.t3.micro` 20 GB gp3
cifrado, privado, Single-AZ em `us-east-1a`, backup 1 dia; parameter group `postgres15` com `rds.force_ssl = 1`; EC2
`t3.micro`, `LabInstanceProfile`, IMDSv2 `required` com hop 1, disco cifrado; subnets 10.0.1/2 (públicas) e
10.0.101/102 (privadas) em 1a/1b; nenhum `aws_iam_*`; **0 ocorrências das senhas na saída do plan**. Plan de recusa
com `ssh_allowed_cidr=0.0.0.0/0`: **exit 1**, mensagem da validation. Parecer V03 disparado antes de qualquer apply.

**Continuação da P31 (V03):** parecer V03 da revisora: APROVADO COM AJUSTES, pode seguir para o apply (0 bloqueia,
4 ajuste, 6 sugestão). Os 10 itens foram aplicados (ver V03). Re-plan: 18 to add; recusa exit 1 já na variável raiz.

### P32 — 02/12/2026

```text
aceito o V03, pode fazer o commit e o apply
```

**O que foi feito (E7):** V03 fechado como "aceito"; commit e push da branch antes do apply (a EC2 clona do GitHub);
`terraform apply` na mesma sessão do Lab; nenhum push na branch até o Moodle responder.

**Continuação da P32 (apply):** commit `d744686` enviado antes do apply. `terraform apply`: **Apply complete! Resources:
18 added, 0 changed, 0 destroyed** (RDS 8 min 58 s; EC2 16 s). Confirmado no Learner Lab o que o plan não alcançava:
parameter group `postgres15` com `rds.force_ssl = 1` (R4) e `backup_retention_period = 1` (R11) foram aceitos.
Boot da EC2 acompanhado por `curl` na página de login (sem SSH).

**Continuação da P32 (boot):** a página de login respondeu **HTTP 200** às 16:46:04 (35ª tentativa; boot de ≈ 17 min
desde 16:28, dominado pelo build da imagem na `t3.micro`). Título "Log in to the site | moodle"; `scripts/health-check.sh`
contra o DNS público: **exit 0, "Moodle está respondendo"**. Confirma ponta a ponta: Docker + Compose v2 com SHA-256,
clone da branch, build com `pgsql`, `install.php` via CLI no RDS com `rds.force_ssl = 1` + `PGSSLMODE=require` (a
conexão TLS funcionou). Console da EC2 (`get-console-output`): 0 ocorrências das senhas; arquivo apagado em seguida.

### P33 — 02/12/2026

```text
[Image #11],[Image #12],[Image #13],[Image #14],[Image #15],[Image #16]
```

(Seis prints de Sirlande com o ambiente no ar: Moodle "Moodle Challenge" pelo DNS público da EC2 (home e login),
resumo e lista da EC2 `moodle-challenge-app` (Executando, `t3.micro`, IMDSv2 Required, `LabRole`, `us-east-1a`) e
resumo e lista do RDS `moodle-challenge-db` (Disponível, PostgreSQL, `db.t3.micro`, `us-east-1a`).)

**O que foi feito:** prints salvos em `docs/img/evidencias/e7-*.png`. O print do resumo da EC2 mostrava o **número da
conta AWS** no ARN da instância: coberto no arquivo antes de salvar (O28). O IP público visível é o da EC2, efêmero e
destruído no fim da sessão.

### P34 — 02/12/2026

```text
quero logar como admin
```

**O que foi feito:** instruções para ler a senha do administrador no `terraform.tfvars` pelo terminal de Sirlande (a
senha não passa pelo chat). `destroy` adiado até o fim do login e dos prints.

### P35 — 02/12/2026

```text
[Image #17]
```

(Image #17: Moodle na AWS logado como administrador — "Welcome, Admin!", Dashboard, menu "Site administration", URL
`/my/` no DNS público da EC2.)

**O que foi feito:** print salvo como `docs/img/evidencias/e7-moodle-aws-dashboard-admin.png` (sem dado sensível).
Prova que a instalação CLI criou o administrador e que o login funciona contra o RDS.

### P36 — 02/12/2026

```text
pode destruir
```

**O que foi feito:** `terraform destroy`: **Destroy complete! Resources: 18 destroyed** (RDS removido em 1 min 53 s).
Conferência direta na AWS: 0 EC2, 0 RDS, 0 VPC e 0 parameter group com o nome do projeto; `terraform state list`
vazio. `terraform.tfstate` e `.backup` apagados (guardavam as senhas em texto). O `terraform.tfvars` (ignorado, 600)
foi mantido para os próximos plans. Custo estimado da E7: ≈ 1 h de recursos ligados ≈ US$ 0,04 do orçamento do Lab (conferir no painel "Used $" do Lab).

### P37 — 02/12/2026

```text
opção A, passar pelo processo de workflow no kiro, tirar evidências, e depois rodar uma verificação completa da prova, procurando vulnerabilidades e pontos de melhoria.
```

**O que foi feito:** decisão D10 (opção A). Commit das evidências da E7. Início da E8 (`terraform-plan.yml`), depois
E9 (Kiro Workflow) e revisão final completa (vulnerabilidades e melhorias).

**Continuação da P37 (E8):** `terraform-plan.yml` implementado pelo Claude: gatilhos `pull_request` (main),
`push` (`feature/**`) e `workflow_dispatch`; `permissions` mínimas; `concurrency`; actions fixadas por SHA
(checkout v4.4.0, configure-aws-credentials v4.3.1 com session token, setup-terraform v3.1.2 com Terraform 1.16.0,
github-script v7.1.0); senhas do plan geradas no runner e mascaradas (não são secrets); `init`, `validate`, `plan
-no-color -detailed-exitcode` sem `-out`; resumo no Step Summary; comentário na PR (cria ou atualiza); passo final que
falha com exit 1 se o plan der erro. Verificações: `actionlint` 0 problemas (inclui shellcheck dos `run:`), pytest 65,
`checar.sh` limpo. Actions habilitado no fork; nenhum secret cadastrado ainda.

### P38 — 02/12/2026

```text
opção A, porém o envio da credencial da AWS vai ser como? estará seguro e protegido?
2- ok para o commit e push
```

**O que foi feito:** expliquei o caminho dos valores (`aws configure get` → pipe → `gh secret set`, cifragem local
libsodium com a chave pública do repo, HTTPS, armazenamento cifrado, mascaramento nos logs, sem secrets para PRs de
forks de terceiros) e os limites (quem tem escrita no repo; credenciais de ~4 h). Credenciais conferidas válidas.
Meu comando de cadastro foi **bloqueado pelo classificador de permissões** do Claude Code (O29); não contornei. Commit
feito **sem push**, até os secrets existirem.

### P39 — 02/12/2026

```text
antes de rodar, esse procedimento está sendo pedido na prova?
```

**O que foi feito:** citei o Entregável 4, passo 2 (os 3 secrets com esses nomes) e o critério "autentica com session
token"; o método de cadastro não é especificado (o stub sugere a interface web).

### P40 — 02/12/2026

```text
em um cenário de aplicação profissional e confiável, a opção por comando é adequada?
```

**O que foi feito:** comparação comando × interface (o comando evita área de transferência e erro de cola) e práticas
profissionais (OIDC sem secrets, role de menor privilégio, Environments com aprovação, SSO local), com o que o Lab
permite.

### P41 — 02/12/2026

```text
aplicar o OIDC nessa prova faz sentido?
```

**O que foi feito:** recomendação D11 — não aplicar OIDC (o Lab bloqueia IAM e o enunciado exige os 3 secrets com
session token); documentar como evolução no `architecture-design.md`.

### P42 — 02/12/2026

```text
confirmo, mande o comando para eu rodar.
```

**O que foi feito:** D11 confirmado; comando de cadastro dos secrets entregue para Sirlande rodar.

### P43 — 02/12/2026

```text
[saída do comando executado por Sirlande com "!": for k in aws_access_key_id aws_secret_access_key aws_session_token; do aws configure get $k | tr -d '\n' | gh secret set "$(echo $k | tr a-z A-Z)" -R Sir-Jr/implement_Moodle; done; gh secret list -R Sir-Jr/implement_Moodle]
AWS_ACCESS_KEY_ID	2026-12-02T20:18:48Z
AWS_SECRET_ACCESS_KEY	2026-12-02T20:18:49Z
AWS_SESSION_TOKEN	2026-12-02T20:18:51Z
```

**O que foi feito:** 3 secrets cadastrados por Sirlande (só nomes e datas na saída). Push do commit `1898201`: **nenhum
workflow disparou** (O30). Pedi para conferir a aba Actions.

### P44 — 02/12/2026

```text
[Image #18]
```

(Image #18: aba Actions do fork — workflows listados, "0 workflow runs", **sem** o aviso de bloqueio de fork.)

**O que foi feito:** minha hipótese (bloqueio de workflows em fork) estava errada. Disparo manual com
`gh workflow run terraform-plan.yml --ref feature/terraform-aws` funcionou: run `46962547659`, **success** —
`terraform validate` "Success!" e **`Plan: 18 to add, 0 to change, 0 to destroy`** no GitHub Actions; senhas como `***`
no log; nenhuma chave AWS no log. Notas de OIDC acrescentadas ao workflow e ao `architecture-design.md` v1.5 (D11).

**Continuação da P44:** commit `docs: documenta oidc…` enviado; o push **disparou** o `Terraform Plan` (run
`46962796938`, success) — o gatilho de push funciona. O mesmo push revelou que o `Terraform Validate` **do template**
falha em 0 s com "workflow file issue": `hashFiles()` no `if` do job não é permitido pelo GitHub (confirmado pelo
`actionlint`; único erro nos 4 workflows). Corrigido (O31). Acrescentado `workflow_dispatch` ao `terraform-validate.yml`
e ao `docker-lint.yml` para gerar execuções verdes antes do merge, sem PR. `actionlint` nos 4 workflows: 0 problemas.

### P45 — 02/12/2026

```text
[Image #19], ok para o commit
```

(Image #19: aba Actions — Terraform Plan #2 (push) ✅, Terraform Validate #1 (push) ❌, Terraform Plan #1 (manual) ✅.)

**O que foi feito:** print salvo como `docs/img/evidencias/e8-actions-antes-da-correcao.png` (registra a falha do
template, O31). Commit e push da correção dos workflows; disparo manual do validate e do docker-lint.

**Continuação da P45:** commit `fix(ci)…` enviado. `Terraform Validate` (manual, run `46963525729`): **success** — a
correção do O31 funcionou. `Docker Lint` (manual, run `46963531782`): **failure** — hadolint DL3008 (linha 17) e DL3059
(linhas 59 e 146), todos em trechos do Dockerfile do template (O32). Correção: `RUN` do `docker-php-ext-configure` +
`install` unificados; `mkdir`/`ln -s`/`a2enmod` unificados; `# hadolint ignore=DL3008` só na linha do `apt-get`, com a
justificativa no comentário. hadolint local: exit 0. Build completo: **ok**; `php -m` com as 10 extensões (curl, gd com JPEG, intl, mbstring, pdo_pgsql, pgsql, SimpleXML, sodium, Zend OPcache, zip); symlink `/var/www/moodledata` e `rewrite` ativos; pytest 65.

### P46 — 02/12/2026

```text
ok para o commit, [Image #20]
```

(Image #20: aba Actions — Docker Lint #1 (manual) ❌, Terraform Validate #2 (manual) ✅, Terraform Plan #2 ✅,
Terraform Validate #1 ❌, Terraform Plan #1 ✅.)

**O que foi feito:** print salvo como `docs/img/evidencias/e8-actions-validate-corrigido.png`. Commit e push da correção
do Dockerfile; acompanhamento do Docker Lint.

**Continuação da P46:** push da correção do Dockerfile disparou o **Docker Lint: success** (run `46982371145`). E8
concluída: Plan (`46962547659`, `46962796938`), Validate (`46963525729`) e Docker Lint (`46982371145`) verdes. E9
preparada: K04 (agente Bug Fix, modelo Auto) sobre os volumes trocados do compose local (V03, item 9).

### P47 — 02/12/2026

```text
estou no painel do kiro, tem que iniciar uma nova sessão? [Image #21]
```

(Image #21: Kiro com a sessão antiga da Spec aberta ("Criar tasks.md", modo Spec) e o `relatorio-kiro.md` aberto no
editor; contador 10.64 / 50.)

**O que foi feito:** orientei abrir **nova sessão** com o agente Bug Fix (a sessão da Spec reenviaria o contexto
acumulado e usa o agente errado) e fechar sem salvar o `relatorio-kiro.md` aberto no Kiro.

### P48 — 02/12/2026

```text
o kiro terminou, verifique o docker-compose.yml
```

**O que foi feito:** diff do Kiro em `docker/docker-compose.yml` correto e limpo (volumes `moodle_code` → `/var/www/html`
e `moodle_data` → `/var/moodledata`, `# TODO` mantido, sem BOM, quebra final presente). pytest 65; `docker compose
config` ok. O workflow Bug Fix não gerou arquivos em `.kiro/`. Impacto encontrado: volumes locais antigos
(`docker_moodle_data` com o código, `docker_moodle_www`) precisam ser removidos antes da E10 (O33).

### P49 — 02/12/2026

```text
não estou identificando o workflow do kiro [Image #22]
```

(Image #22: Kiro com o painel **WORKFLOWS** aberto — "Workflow runs: Enabling workflows allows Kiro to create and run
multi-step workflows in your sessions. Enable in settings" — e a lista **RECIPES / Global**: autoresearch,
feature-pipeline, goal, **investigate** ("Single-step read-only…"), publish-pr, ralph, semantic-review-multi-model. À
direita, a sessão Bug Fix concluída com o resumo em 5 linhas; "Est. Credits Used: 0.49"; contador 11.16 / 50.)

**O que foi feito:** o print revelou que os **Kiro Workflows** do enunciado (`feature-pipeline`, `investigate`) são um
recurso próprio, desligado por padrão, e não os agentes da tela "New Session" (O34). O K04 (Bug Fix) fica como uso
adicional do Kiro; a evidência do Entregável 5 vem de um workflow `investigate` (K05). Print salvo como
`docs/img/evidencias/e9-kiro-bugfix-concluido.png`.

### P50 — 02/12/2026

```text
é essa opção? [Image #23]
```

(Image #23: Settings do Kiro com `kiroAgent.workflows.enabled` marcado — "Let the agent create and run multi-step
workflows in your sessions… Changes apply to new sessions" — e o aviso "Workflows enabled. Reload the window".)

**O que foi feito:** confirmado; orientei recarregar a janela e abrir uma sessão nova para o K05. Print salvo como
`docs/img/evidencias/e9-kiro-workflows-habilitado.png`.

### P51 — 02/12/2026

```text
[Image #24] qual agente para essa etapa?
```

(Image #24: recipe `investigate` aberta — "Single-step read-only investigation. The orchestrator supplies a
self-contained brief; a planner agent investigates and writes a findings report", 1 passo com o agente `wf-planner`;
botão ▷ ao lado da recipe; nova sessão com modo "Default" e modelo Auto.)

**O que foi feito:** orientei **não** escolher agente built-in (Spec/Plan/Bug Fix): o workflow usa o próprio `wf-planner`;
manter "Default" e disparar pela recipe (▷) ou pedindo no chat para rodar o workflow `investigate`. Print salvo como
`docs/img/evidencias/e9-kiro-recipe-investigate.png`.

### P52 — 02/12/2026

```text
o kiro terminou o investigate, verifique [Image #25]
```

(Image #25: painel WORKFLOW RUNS com `investigate-moodle-postgre…` em COMPLETED ✓; card "Workflow report — investigate,
Completed at 7:40PM, wf-planner, 0.62 credits"; resumo com causa raiz, agravante (volume) e correção recomendada.)

**O que foi feito:** li o relatório inteiro (`.agents/tasks/investigate-moodle-postgres.md`, 68 linhas, sem dado
sensível); nenhum arquivo do projeto alterado pelo workflow. Avaliação: causa raiz correta; 2 afirmações falsas e
correção não aplicável (ver K05 em `relatorio-kiro.md`). Rascunho da descrição de 2–5 linhas para o `entrega.md`
proposto a Sirlande. Print salvo como `docs/img/evidencias/e9-kiro-workflow-investigate-concluido.png`.

### P53 — 02/12/2026

```text
ok para os commits, saldo 11.95
```

**O que foi feito:** commits da E9. Saldo do Kiro: 11,95 / 50 → K05 custou 0,79 (11,16 → 11,95). Total gasto no Kiro
até aqui: 11,95 (K01 Spec ≈ 9,35; tarefa 2 ≈ 0,76 + diferença não explicada ≈ 0,53; K04 0,52; K05 0,79). A descrição de
2–5 linhas do Workflow para o `entrega.md` segue como rascunho, aguardando aprovação de Sirlande.

### P54 — 02/12/2026

```text
atualize o print do workflow por esse [Image #26]
```

(Image #26: mesmo run `investigate-moodle-postgre…` COMPLETED, agora com o card "Workflow report" expandido mostrando o
resumo do `wf-planner` e o caminho do relatório `.agents/tasks/investigate-moodle-postgres.md`; contador 11.95 / 50.)

**O que foi feito:** `docs/img/evidencias/e9-kiro-workflow-investigate-concluido.png` substituído pelo novo print.

### P55 — 02/12/2026

```text
concordo com a ordem, pode remover os volumes, mas antes quero confirmar o docker lint que não está verde no all workflows do git hub, e o documento oidc [Image #27]
```

(Image #27: aba Actions com 7 runs — Docker Lint #3 e #2 ✅ (push), Docker Lint #1 ❌ (manual), Terraform Validate #2 ✅,
Terraform Plan #2 ✅, Terraform Validate #1 ❌ (push do commit "docs: documenta oidc…"), Terraform Plan #1 ✅.)

**O que foi feito:** expliquei que os ❌ são runs anteriores às correções (Docker Lint #1 → O32; Terraform Validate #1 →
O31; o nome do run é o título do commit, não o documento de OIDC) e recomendei mantê-los no histórico como antes/depois.
Mostrei os 3 trechos de OIDC (`architecture-design.md` linhas 260 e 286; `terraform-plan.yml` linha 19). Print salvo
como `docs/img/evidencias/e8-actions-depois-da-correcao.png`. **E10:** removidos `docker_moodle_data`,
`docker_moodle_www` e `docker_db_data` (o último estava preso ao contêiner `docker-db-1` em "Created", da Aula 11,
removido com `docker compose down` só deste projeto; os outros projetos Docker não foram tocados). `.env` local conferido
sem exibir valores (600, ignorado, chaves completas, senhas do banco coincidentes, sem senha de exemplo).
`docker compose up -d --build`: `docker-db-1` healthy, `docker-moodle-1` Up `8080->80`; `http://localhost:8080` →
instalador "Moodle 4.1.22+"; `health-check.sh` ✓; o volume novo `moodle_code` contém o código (desmente de novo a
afirmação do Kiro no K05).

### P56 — 02/12/2026

```text
opção A, pode instalar pela linha de comando
```

**O que foi feito:** instalação CLI no contêiner local, como `www-data`, com as senhas lidas do ambiente do contêiner
(`.env`), `wwwroot=http://localhost:8080`, `--chmod=2770`: **"Installation completed successfully."** (exit 0; log
temporário apagado do contêiner). `/login/index.php` → **HTTP 200** "Log in to the site | moodle". Persistência:
`docker compose restart moodle` → HTTP 200 de novo (critério de volumes da rubrica do template).

### P57 — 02/12/2026

```text
[Image #28], [Image #29], [Image #30],[Image #31],[Image #32], [Image #33]
```

(Seis prints do Moodle local: home "Moodle Challenge", login com a senha mascarada, Dashboard "Hi, Admin!" em
`localhost:8080/my/`, My courses, Site administration e o perfil "Admin User" com o último IP `172.18.0.1` (rede
interna do Docker).)

**O que foi feito:** prints salvos como `docs/img/evidencias/e10-moodle-local-*.png` (nenhum dado sensível). README
reescrito (pré-requisitos, estrutura, ambiente local com a instalação CLI, Terraform passo a passo com a URL pública,
destroy, CI/CD atualizado). `checar.sh` (links ok) e `pytest -v`: **65 passed**. Falta o print do `docker compose ps`.

### P58 — 02/12/2026

```text
[Image #34], [Image #35], [Image #36]
```

(Image #34: `docker.exe compose ps` — `docker-db-1` postgres:15 "Up 28 minutes (healthy)" 5432/tcp; `docker-moodle-1`
docker-moodle "Up 25 minutes" `0.0.0.0:8080->80/tcp`. Images #35 e #36: `pytest -v` com os 65 testes listados e
"65 passed in 0.53s".)

**O que foi feito:** prints salvos como `e10-docker-compose-ps.png`, `e10-pytest-v-parte1.png` e
`e10-pytest-v-parte2.png`. E10 pronta para commit.

### P59 — 02/12/2026

```text
ok para o commit, o laboratorio acabou a sessão, se precisar iniciar novamente me avise
```

**O que foi feito:** commit da E10; início da E11 (V04 da revisora + revisão de segurança). Sessão do Lab encerrada
(sem recursos ativos: tudo destruído na E7); as credenciais locais e os secrets do GitHub agora estão expirados — o
`terraform-plan.yml` falhará até nova atualização (esperado).

**Continuação da P59 (E11):** parecer V04 (conformidade) disparado na revisora. Revisão de segurança pelo Claude:
(a) manual — `repo_ref`/`repo_url`/`compose_version` sem `validation` e interpolados no `user_data.sh` (injeção de
comando no boot); `health-check.yml` com `${{ github.event.inputs.moodle_url }}` direto no `run:` (injeção de
expressão); actions dos workflows do template e imagem `hadolint/hadolint` sem fixação por SHA/digest; compose local
publicando `0.0.0.0:8080`. (b) **Trivy** `config` (imagem `aquasec/trivy`, só leitura): Dockerfile DS-0002 (HIGH, sem
`USER` não root), DS-0026 (LOW, sem `HEALTHCHECK`); database AWS-0077, 0133, 0176, 0177; networking AWS-0104 (CRITICAL,
egress irrestrito no `sg-app`), 2× AWS-0164 (HIGH, IP público nas subnets públicas), AWS-0178 (Flow Logs). Classificação
em tabela única após o V04.

### P60 — 02/12/2026

```text
aprovo todas, cite a D06 e deixe o B6 para 09/12
```

**O que foi feito (E11, 4 blocos):** (1) Terraform — `validation` em `repo_ref`, `repo_url`, `compose_version` (11 casos
testados; as injeções `";curl…;"` e `$(id)` são recusadas) e `default_tags` de governança com `owner`/`environment`;
(2) workflows — `health-check.yml` com input por `env` + validação de URL (6 casos), `permissions` e timeout; actions de
todos os workflows fixadas por SHA; hadolint fixado por digest (2.15.1); (3) Docker — compose local em
`127.0.0.1:8080`, `HEALTHCHECK` em notação JSON (1ª versão em shell form reprovada pelo hadolint DL3025, corrigida),
contêiner "healthy", login HTTP 200 com dados preservados; (4) documentação — `architecture-design.md` v1.6 (itens
A2–A6, A12, seção "Varredura de segurança (Trivy)"), Spec (ajuste manual nº 11), relatório do Kiro e plano (D12),
diagrama sem o rótulo solto, README. V04 respondido e fechado. Verificação: fmt, validate, pytest 65, actionlint,
hadolint, checar.sh limpos.

### P61 — 02/12/2026

```text
[Image #37], onde é o print dois [Image #38]?
```

(Image #37: terminal — `terraform fmt -check -recursive && terraform validate` → "Success! The configuration is
valid." e `exit=0`. Image #38: run do Actions, job "Terraform Plan" — "Set up job" baixando as 4 actions pelo SHA e o
início do step "Terraform Plan".)

**O que foi feito:** prints salvos como `e11-terraform-fmt-validate.png` e `e11-actions-plan-actions-por-sha.png`;
orientei usar "Search logs" com `Plan:` para chegar à linha final do plan.

### P62 — 02/12/2026

```text
[Image #39] aqui?
```

(Image #39: run 46962796938, job "Terraform Plan" com a busca "plan" parada no "Set up job"; o step "Terraform Plan"
fechado; "Annotations: 1 warning".)

**O que foi feito:** orientei abrir o step e buscar `Plan:` (ou usar o Summary).

### P63 — 02/12/2026

```text
[Image #40]
```

(Image #40: step "Terraform Plan" aberto com a linha 571 `Plan: 18 to add, 0 to change, 0 to destroy.` destacada e os
6 outputs.)

**O que foi feito:** print salvo como `e11-actions-terraform-plan.png` (item 1 do V04 concluído). Annotation do run lida
pela API: aviso de depreciação do Node.js 20 (O36).

### P64 — 02/12/2026

```text
o workflow permanece assim está tudo ok? [Image #41]
```

(Image #41: aba Actions — mais recentes de cada workflow verdes (Docker Lint #3, Terraform Validate #2, Terraform Plan
#2); ❌ só nos runs antigos Docker Lint #1 e Terraform Validate #1.)

**O que foi feito:** confirmei (o que vale é o run mais recente de cada workflow; os ❌ são o "antes" de O31/O32;
Health Check agendado para 09/12) e recomendei commits locais com push em 09/12 (D14).

### P65 — 02/12/2026

```text
aprovo os commits locais
```

**O que foi feito:** 4 commits locais da E11; **sem push** até 09/12 (D14).

### P66 — 02/12/2026

```text
eu posso ativar o lab novamente para rodar as pendências antes do dia 9/12, apenas rodar e ver se está tudo ok, sem PR.
```

**O que foi feito:** confirmei que a regra D05 só proíbe o PR. Preparei o B6 antes da sessão do Lab: regras do `sg-app`
em recursos `aws_vpc_security_group_ingress_rule`/`egress_rule` (com regras inline, a saída 5432 → `sg-db` criaria
ciclo com o `sg-db`), saída restrita a TCP 443 e 80 para a internet e 5432 só para o `sg-db`, SSH com `count`. `fmt`,
`validate`, pytest 65, `checar.sh` ok. Trivy: AWS-0104 continua nas regras 443/80 (destino `0.0.0.0/0`) — mitigação
parcial registrada como risco residual. Documento v1.7, Spec (Req 7.3, tabela de egress, ajuste manual nº 12), README e
diagrama atualizados. **Sem commit**: só depois do `apply` de teste provar que o boot funciona com a saída restrita.

### P67 — 02/12/2026

```text
certo, vamos fazer amanhã esse teste devido ao tempo de agora, quais as outras pendências? relatórios?
```

**O que foi feito:** teste do B6 no Lab adiado para 03/12. Estado da prova salvo na memória persistente. Levantamento das
pendências (relatórios incluídos) apresentado a Sirlande.

### P68 — 02/12/2026

```text
no kiro eu usei Rode o workflow investigate com este objetivo: investigar, sem alterar nenhum arquivo, por que o Moodle do ambiente local (docker/docker-compose.yml e docker/Dockerfile) não se conecta sozinho ao PostgreSQL ao rodar docker compose up -d: o contêiner recebe MOODLE_DATABASE_HOST, MOODLE_DATABASE_USER e as demais variáveis pelo .env, mas o Moodle abre o instalador web. Verificar se o Dockerfile tem entrypoint ou gera o config.php, quais extensões PHP o driver pgsql exige e como o compose passa as variáveis. Relatório em até 8 linhas: causa raiz, evidências (arquivo:linha) e correção recomendada para o ambiente local.
```

**O que foi feito:** texto literal do K05 registrado em `relatorio-kiro.md` (seção nova "K05"). Relatório do Kiro
completo (K01–K05).

### P69 — 02/12/2026

```text
deixe eu ler o rascunho P52
```

**O que foi feito:** reapresentei o rascunho da descrição do Kiro Workflow (que estava só no chat).

### P70 — 02/12/2026

```text
aprovo o rascunho, guarde para o entrega.md
```

**O que foi feito:** decisão D15 — texto aprovado por Sirlande, guardado abaixo para o campo "Descrição" do
Entregável 5 no `entrega.md` (E12, 09/12):

> Executei a recipe `investigate` do Kiro Workflows (passo único, agente `wf-planner`, somente leitura) para diagnosticar por que o Moodle local abria o instalador web em vez de conectar ao PostgreSQL. O workflow identificou corretamente a causa raiz: a imagem não tem entrypoint que gere o `config.php` a partir das variáveis `MOODLE_DATABASE_*`. Rejeitei duas conclusões: a de que o volume nomeado apagaria o código, desmentida pelo deploy na AWS, e o entrypoint sugerido, que quebraria a instalação na EC2. O diagnóstico confirmou a instalação via CLI que adotamos no `user_data.sh`.

### P71 — 02/12/2026

```text
Ok, eu vou estudar a arquitetura.md do trabalho, vou anotar os pontos que eu tive dificuldade, e depois mando o relatório das decisões, sobre a parte que o professor merece ter mais atenção, quais etapas são as mais sensíveis e importantes?
```

**O que foi feito:** roteiro de estudo com as etapas mais sensíveis e onde estão no `architecture-design.md`, sem
escrever as observações (que são de Sirlande).

### P72 — 02/12/2026

```text
ok, vou estudar e depois mando as anotações. Essas etapas vão passar por revisão na próxima sessão? quero deixar bem documentado para o professor ter facilidade na hora de lidar com essas etapas da minha prova
```

**O que foi feito:** plano da próxima sessão (teste do B6, push, leitura das anotações, guia de avaliação, parecer V05)
e proposta de `docs/GUIA-AVALIACAO.md` (aguarda aprovação). Registrado erro de tratamento (O37).

### P73 — 02/12/2026

```text
acho que esse guia pode ter uma parte só para no readme.md
```

**O que foi feito:** decisão D16 — o guia de avaliação vira uma **seção do README** ("Guia de avaliação (para o
professor)": mapa da correção, verificação rápida, etapas sensíveis, divergências e defeitos do template,
transparência), com detalhes por link para o `architecture-design.md`; nada de arquivo separado. Escrita na próxima
sessão, depois das anotações de Sirlande.

### P74 — 08/12/2026 (nova sessão, depois de uma pausa da prova)

```text
onde paramos?
```

**O que foi feito:** reconstruí o estado pela memória persistente, pelo `git status` e pelos relatórios: E0–E11
concluídas, 4 commits locais sem push (D14), B6 sem commit e **teste do B6 no Lab, marcado para 03/12, não feito** (sem
tfstate, nenhum arquivo alterado depois de 02/12). Propus fazer o teste antes de 09/12, ou desfazer o B6.

### P75 — 08/12/2026

```text
eu dei uma pausa na prova para focar nas outras matérias, retornei agora, me traga a atualização do que já foi criado, testado e aprovado do projeto, quero as pendências. depois disso eu vou abrir um novo lab e atualizar as credenciais
```

**O que foi feito:** quadro E0–E11 (entregue, como foi testado, parecer) e pendências em ordem: teste do B6, commit e
push, Guia de avaliação (D16), PR no fork e E12 a partir de 09/12, só com permissão (D05).

### P76 — 08/12/2026

```text
qual arquivo estamos usando para salvar os exports da sessão? a nossa conversa aqui?
```

**O que foi feito:** expliquei que não há export configurado: o registro é este relatório, escrito à mão com os prompts
literais, e as transcrições brutas do Claude Code ficam fora do repositório (podem ter dados sensíveis). Citei o
`/export` como opção.

### P77 — 08/12/2026

```text
legal, vamos manter com esse trabalho antes do final dessa sessão que eu vou te avisar, salve toda essa nossa interação, beleza? vou iniciar o lab
```

**O que foi feito:** combinado registrar a sessão inteira (P74 em diante) neste relatório.

### P78 — 08/12/2026

```text
manda novamente o comando para eu atualizar manualmente as novas credenciais
```

**O que foi feito:** passos: (1) colar as credenciais do Lab no `~/.aws/credentials` no próprio terminal, fora do chat;
(2) o comando dos 3 secrets (o mesmo de 02/12, P39); (3) conferir com `aws sts get-caller-identity` sem mostrar a conta.

### P79 — 08/12/2026

```text
[comando executado por Sirlande com "!": o laço "aws configure get … | gh secret set … -R Sir-Jr/implement_Moodle" e "gh secret list"]
AWS_ACCESS_KEY_ID	2026-12-09T02:16:17Z
AWS_SECRET_ACCESS_KEY	2026-12-09T02:16:18Z
AWS_SESSION_TOKEN	2026-12-09T02:16:20Z
```

**O que foi feito:** a conferência deu `ExpiredToken`: o `~/.aws/credentials` não tinha sido atualizado (última
alteração 08/12 00h05), então os secrets receberam as credenciais vencidas (O38). Pedi para refazer na ordem certa.

### P80 — 08/12/2026

```text
pelo comando do bloco de notas é mais rápido, vamos fazer com ele
```

**O que foi feito:** comando `notepad.exe "$(wslpath -w ~/.aws/credentials)"` e, depois, `sed` para tirar o `\r` das
quebras de linha do Windows. Sirlande editou o arquivo; conferi: arquivo salvo às 23h21 e credenciais válidas. Rodei o
`terraform plan` do B6: **23 to add, 0 to change, 0 to destroy**, com as 3 regras de saída e 2 de entrada do `sg-app`.

### P81 — 08/12/2026

```text
mande o comando do secrets
```

**O que foi feito:** reenviei o comando. Saída de Sirlande: os 3 secrets regravados às 02:22 UTC (23h22 BRT), depois das
credenciais novas.

### P82 — 08/12/2026

```text
pode rodar o apply
```

**O que foi feito:** `terraform apply` do plan salvo, em segundo plano: **23 recursos criados**, sem erros. Na AWS, as
regras do `sg-app` ficaram só 443, 80 e 5432 (esta só para o `sg-db`); a regra padrão "liberar tudo" não existia. A EC2
de teste clonou `bf6ae86` (`origin`), sem os 4 commits locais.

### P83 — 08/12/2026

```text
ok, me avisa quando terminar, enquanto isso solicite a revisora para ela fazer uma análise do que criamos e planejamos até o momento. O objetivo dela é encontrar erros e aprovar. quando ele encerrar, ele deve fazer um relatório para você ler, e também perguntas preparatórias para você responder sobre o nosso desenvolvimento até aqui.
```

**O que foi feito:** parecer **V05** pedido à revisora (somente leitura, sem terraform). Resultado: APROVADO COM
AJUSTES, 1 bloqueia, 8 ajuste, 4 sugestão, e 12 perguntas preparatórias (Q1–Q12). Conferi os dois achados mais sérios:
o enunciado diz "`sg-app` … permite saída irrestrita" (módulo `networking`), o que o B6 contraria (item 1), e o `gh`
deste repositório apontava para o repositório do professor (item 6). Respondi as 12 perguntas no próprio V05 (R1–R12).

### P84 — 08/12/2026

```text
sim, devemos seguir o enunciado e cumprir com suas solitações. a revisão da revisora trouxe pendências a serem corrigidas? ressalvas, críticos?
```

**O que foi feito:** decisão **D17**: seguir o enunciado, ou seja, saída irrestrita no `sg-app` e B6 como evolução
testada. Respondi que não havia nada crítico fora o item 1, que a D17 resolve, e listei os 13 itens com a situação de
cada um.

### P85 — 08/12/2026

```text
pode fazer o set-default e o push hoje, quando der, gostaria que houvesse uma revisão nas evidências, os prints, para ver se todos que estão lá são necessários ou se tem print irrelevante
```

**O que foi feito:** `gh repo set-default Sir-Jr/implement_Moodle` (D20) e push aprovado para hoje (D19, altera a D14).
Revisão das evidências pedida à revisora (`V05-evidencias.md`): 8 obrigatórios, 6 complementares, 12 redundantes e 1
irrelevante, com 5 remoções recomendadas. O Moodle respondeu às 23h40, cerca de 7 minutos depois da EC2. O
`scripts/health-check.sh` local deu exit 0, e o **`health-check.yml` rodou verde no Actions** (run 48214968649, 11 s;
aviso do Node 20 já registrado no O36). Isso valida o B6. Guardei o código do B6 em
`docs/processo/evolucoes/b6-sg-app-saida-restrita.patch` e voltei a Spec, o README, o diagrama e o documento à versão
commitada.

### P86 — 08/12/2026

```text
[Image #1] Onde está o Console EC2 → Security Groups → moodle-challenge-sg-app → aba "Outbound rules"
```

(Image #1: console EC2, lista de security groups, `sg-app` selecionado, painel "Detalhes".)

**O que foi feito:** indiquei a aba "Regras de saída". O print mostrava o número da conta (canto superior e
"Proprietário") e **não foi salvo** (O39). Pedi recortes só da tabela de regras.

### P87 — 08/12/2026

```text
[Image #2], [Image #3] verifique
```

(Image #2: "Regras de saída (3)": 443 e 80 para `0.0.0.0/0`, 5432 para o `sg-db`. Image #3: "Regras de entrada (2)":
22 de `203.0.113.10/32` (IP de documentação) e 80 de `0.0.0.0/0`.)

**O que foi feito:** sem dado sensível; salvos como `e11b-sg-app-saida.png` e `e11b-sg-app-entrada.png`.

### P88 — 08/12/2026

```text
qual o caminho do  run do health-check
```

**O que foi feito:** link do run e o caminho pela aba Actions.

### P89 — 08/12/2026

```text
é aqui? [Image #4]
```

(Image #4: resumo do run "Moodle Health Check #1", Success, `workflow_dispatch`, `bf6ae86`, job verde.)

**O que foi feito:** salvo como `e11b-actions-health-check.png`; sugeri o print do passo com a saída do script.

### P90 — 08/12/2026

```text
o complemento é aqui?
```

**O que foi feito:** a imagem não chegou; pedi para colar de novo.

### P91 — 08/12/2026

```text
[Image #5]
```

(Image #5: job `health-check` com o passo "Tornar o script de health check executável" aberto.)

**O que foi feito:** indiquei o passo certo, "Executar health check na URL fornecida".

### P92 — 08/12/2026

```text
é esse aqui?[Image #6]
```

(Image #6: passo "Executar health check na URL fornecida": tentativa 1/3 e "✓ Moodle está respondendo em http://ec2-…".)

**O que foi feito:** salvo como `e11b-actions-health-check-log.png`.

### P93 — 08/12/2026

```text
[Image #7]
```

(Image #7: home "Moodle Challenge" no DNS da EC2 de teste, sem login.)

**O que foi feito:** não salvo; a revisora recomendou o print logado, que prova a leitura no RDS.

### P94 — 08/12/2026

```text
qual é a senha?
```

**O que foi feito:** não mostrei a senha no chat. Passei o `grep` no `terraform.tfvars` para Sirlande rodar no próprio
terminal, sem o `!`.

### P95 — 08/12/2026

```text
[Image #8]
```

(Image #8: Dashboard "Welcome, Admin!" em `/my/` no DNS da EC2 de teste.)

**O que foi feito:** salvo como `e11b-moodle-aws-dashboard.png`. `terraform destroy`: **23 destruídos**. Conferi com a
AWS CLI que não sobrou EC2, RDS, VPC nem SG `moodle-challenge`. Apaguei o tfstate local e o plan salvo (eles guardam as
senhas). Documentação ajustada à D17: `architecture-design.md` v1.7 (AWS-0104 mantido por requisito, com a evolução
testada), linha no plano §5, `.gitignore` com o lock do state (V05 item 8) e anotação no K04 (item 12). `main.tf`
revertido; `fmt`, `validate`, pytest 65 e `checar.sh` ok.

### P96 — 08/12/2026

```text
pode remover os 5 prints redundantes, vai precisar do print do destroy?
```

**O que foi feito:** decisão **D18**: removidos `e10-moodle-local-home`, `-login`, `-meus-cursos`,
`-site-administration` e `e11-actions-lista` (continuam no histórico). Respondi que o print do `destroy` não é
necessário: o enunciado não pede apply nem destroy, e a remoção está provada pela AWS CLI (registro acima).
Corrigi uma afirmação minha (O40). V05 respondido e copiado para `docs/processo/pareceres/`, com o `V05-evidencias.md`.

### P97 — 09/12/2026

```text
vamos fazer o que falta
```

**O que foi feito:** perguntei três coisas a Sirlande: como escrever o Guia de avaliação, se a PR no fork podia ser
aberta e se o print do Docker devia ser refeito. As respostas: (1) escrever o guia sem as anotações de estudo; (2) **PR
não**: "o professor já disse, se o PR ser aberto não tem como voltar atrás, essa etapa só pode ser realizada quando
tudo estiver feito, correções realizadas e o ambiente deve estar reaplicável, tem que rodar na máquina do professor,
por isso até recomendo fazer um git clone em uma pasta de teste e subir a prova inteira seguindo o passo a passo que
vamos deixar para o professor rodar os comandos da nossa avaliação"; (3) refazer o print do Docker local. Escrevi a
seção "Guia de avaliação (para o professor)" no README, no lugar da antiga seção "Avaliação": mapa dos entregáveis,
verificação rápida sem AWS, verificação na AWS, pontos de atenção, divergências entre prova e template, defeitos do
template e transparência.

### P98 — 09/12/2026

```text
você tem permissão de abrir via terminal o docker
```

**O que foi feito:** abri o Docker Desktop pelo terminal (engine 29.5.3). Fiz o `git clone -b feature/terraform-aws`
do fork numa pasta temporária (`0c62db8`) e rodei os passos 1 e 2 do guia: pytest com 65 passed; `terraform init
-backend=false`, `fmt -check` e `validate` ok **sem credenciais AWS**.

### P99 — 09/12/2026

```text
mande o endereço do fork dessa avalição do github, quero ver os commits lá
```

**O que foi feito:** enviei o link dos commits da branch `feature/terraform-aws`.

### P100 — 09/12/2026

```text
está correto essa saída? [saída de "git remote -v": origin = Sir-Jr/implement_Moodle; upstream = AleTavares/implement_Moodle, fetch e push]
```

**O que foi feito:** confirmei que a configuração é a padrão de um fork. Recomendei desligar o push para o `upstream`
(V05, item 6).

### P101 — 09/12/2026

```text
pode rodar
```

**O que foi feito:** rodei `git remote set-url --push upstream DISABLED` (D21).

### P102 — 09/12/2026

```text
[Image #10] não houve mais commits e push nesse fork?
```

(Image #10: página do fork na branch `main`: "3 commits ahead of AleTavares/implement_Moodle:main", 9 commits.)

**O que foi feito:** expliquei que a imagem mostrava a `main`, e que o trabalho todo está na `feature/terraform-aws`
(42 commits). Os 3 commits próprios da `main` são da Aula 11 e já estão contidos na feature.

### P103 — 09/12/2026

```text
certo, muito bem, é bom manter uma branch com o estado original da prova e outra para implementações, para o contexto da prova, o merge na main é recomendado?
```

**O que foi feito:** o enunciado aceita "main ou nome da branch" (linha 235) e pede o plan como comentário na PR (linha
131). Recomendei **não fazer o merge**: deixar a PR aberta só para o comentário, criar a tag `prova-p2-entrega` no
commit final e fazer os links do `entrega.md` pela tag ou pelo hash. Implementações posteriores iriam numa branch nova.

### P104 — 09/12/2026

```text
ok, sem merge, vamos seguir a recomendação da avalização.
```

**O que foi feito:** decisão D22. No clone limpo, o 1º `docker compose up` misturou o teste com o ambiente local
(O42). Derrubei os contêineres sem `-v` e refiz o teste com `-p teste-limpo`: build ok, contêineres "healthy", porta
`127.0.0.1:8080`, instalação pelo comando do README concluída em ~60 s e `health-check.sh` com exit 0.

### P105 — 09/12/2026

```text
[Image #11]
```

(Image #11: `docker.exe compose -p teste-limpo ps` com os dois contêineres "healthy" e `127.0.0.1:8080->80/tcp`.)

**O que foi feito:** salvo como `e11b-docker-compose-ps.png`.

### P106 — 09/12/2026

```text
não precisa repetir na AWS, sigo sua recomendação, mande o comando grep novamente
```

**O que foi feito:** decisão D23. Mandei o `grep` da senha do `.env` do clone para Sirlande rodar no próprio terminal,
sem passar pelo chat.

### P107 — 09/12/2026

```text
[Image #12]
```

(Image #12: Dashboard "Welcome, Admin!" em `localhost:8080/my/`.)

**O que foi feito:** salvo como `e11b-moodle-local-dashboard.png`. Rodei `down -v` só no projeto `teste-limpo`,
apaguei o clone e a imagem de teste; os volumes `docker_*` de Sirlande ficaram intactos. Registrei o teste limpo no
guia do README.

### P108 — 09/12/2026

```text
li o guia, pode fazer o commit e o push
```

**O que foi feito:** os commits `80d7415` (guia de avaliação e os 2 prints do teste limpo) e `a2b9038` (relatório)
foram enviados. Nenhum workflow rodou, porque a mudança foi só em documentação.

### P109 — 09/12/2026

```text
o lab anterior continua válido, confira
```

**O que foi feito:** confirmei que as credenciais valiam às 00h41 e que a sessão do Lab expirava por volta de 03h20. Os
secrets de 23h22 eram dessas mesmas credenciais. Descrevi a PR (só no fork, sem merge) e pedi o OK explícito.

### P110 — 09/12/2026

```text
pode abrir a PR no fork
```

**O que foi feito:** abri a **PR #1** no fork (`feature/terraform-aws` → `main`, com `-R Sir-Jr/implement_Moodle`).
Os três checks passaram: Terraform Plan, Validate Terraform e docker-lint. O plan foi publicado como comentário ("Plan:
18 to add, 0 to change, 0 to destroy"). Conferi o comentário inteiro: nenhum número de conta, e as senhas aparecem como
`(sensitive value)`.

### P111 — 09/12/2026

```text
mande o endereço da página do print
```

**O que foi feito:** mandei o link direto para o comentário do plan.

### P112 — 09/12/2026

```text
[Image #13], [Image #14]
```

(Image #13: fim do plan com "Plan: 18 to add…" e "All checks have passed". Image #14: comentário do `github-actions`
"Terraform Plan — ✅ ok", com o início do plan.)

**O que foi feito:** os dois prints foram salvos como `e12-pr-comentario-plan-fim.png` e
`e12-pr-comentario-plan-inicio.png`. O rascunho do `entrega.md` foi escrito com os links pela tag `prova-p2-entrega`.

### P113 — 09/12/2026

```text
o nome completo é Sirlande Martins de Oliveira Junior, me mande um visão geral resumida de obersevações e ferramenta de IA para eu ter uma base do contexto do nosso trabalho, em seguida vou fazer os textos
```

**O que foi feito:** corrigi o nome no rascunho e mandei uma base de fatos para as duas seções, sem escrever o texto.

### P114 — 09/12/2026

```text
mantenha como planejado
```

**O que foi feito:** o título da PR da disciplina fica `[Prova P2] RA: 6325269 - Sirlande Martins`.

### P115 — 09/12/2026

```text
essa avaliação tem alguma parte que pede reflexão? ou é essa etapa de agora?
```

**O que foi feito:** respondi que a parte prática não tem seção de reflexão; o texto pessoal está em Observações e em
Ferramentas de IA. Lembrei a linha 11 do enunciado: a outra metade da nota é uma prova teórica escrita, sem consulta.

### P116 — 09/12/2026

```text
monte o simulado depois que eu entregar a prova, vamos fazer rodadas de estudo de conceitos e das partes que mais valem ponto da prova, docker, terraform, arquitetura, etc. vou escrever os textos
```

**O que foi feito:** o simulado ficou agendado para depois da entrega e salvo na memória.

### P117 — 09/12/2026

Sirlande colou os textos das seções "Observações" e "Ferramentas de IA utilizadas", escritos por Sirlande. O texto
literal, com as três correções da P118, é o que está no `entrega.md` (`entregas/provaSegundoBi/6325269/entrega.md` no
fork da disciplina).

**O que foi feito:** colei os textos sem alterar nada e apontei três afirmações que iam além dos registros.

### P118 — 09/12/2026

```text
pode aplicar as três correções
```

**O que foi feito:** aplicadas as três correções: "12 ajustes que a revisão encontrou" (os itens vieram do V02);
"health-check verde (no Actions, em 08/12)" (em 02/12 foi só o script local); "precisei prever swap" (o swap existe
desde a E5, como prevenção).

### P119 — 09/12/2026

```text
pode fazer o commit, o push e a tag
```

**O que foi feito:** commit `7945f7f`, com os prints `e12-*` e o relatório, push e tag anotada `prova-p2-entrega` nesse
commit. O hash foi preenchido no `entrega.md`, e os 22 links responderam HTTP 200. Criei a branch local `prova2/6325269`
no fork da disciplina, a partir de `upstream/main`, só com o `entrega.md` e sem commit. **O push do `7945f7f` disparou
o Terraform Plan na PR #1 com a sessão do Lab já encerrada (O43).**

### P120 — 09/12/2026

```text
[comando executado por Sirlande com "!": code …/entregas/provaSegundoBi/6325269/entrega.md]
```

**O que foi feito:** o `entrega.md` foi aberto no VS Code para leitura.

### P121 — 09/12/2026

```text
antes do ok, as últimas revisões trouxeram resultados positivos? nada ficou pendente para ser corrigido?
```

**O que foi feito:** quadro do V05 (12 itens resolvidos; o 13, a data-limite, fica com Sirlande) e das lacunas das
evidências. Avisei que o guia do README e o `entrega.md` ainda não tinham passado pela revisora e recomendei o V06.

### P122 — 09/12/2026

```text
pode pedir a V06 para a revisora
```

**O que foi feito:** o V06 foi **REPROVADO (por enquanto)**, com 1 item que bloqueia, 2 ajustes e 4 sugestões. O item
que bloqueia: o plan da PR #1 falhou no commit da tag com 403, o comentário do plan foi sobrescrito com "❌ erro" e
**o texto do erro expôs o número da conta AWS e o usuário do Lab** no fork público (O45). Conferi: o `sts` dizia "OK",
mas o EC2 negava as chamadas, porque a sessão do Lab tinha acabado (O44).

### P123 — 09/12/2026

```text
sim, autorizo correções, e se quiser rodar toda a parte do lab completa novamente você tem a minha permissão e a revisora também. Antes de chegar a etapa final, lembre-se de atualizar nos docs com as novas conversas literais que tivemos e vamos ter até a etapa final. e também registre esses erros que você cometeu.
```

**O que foi feito:** apaguei o comentário `7539550069` (com o histórico de edições) e o run `48229291137`. Varri os logs
de todos os runs do fork atrás de números de 12 dígitos: nenhum restante. O vazamento ficou público de ~01h33 a ~01h50.

### P124 — 09/12/2026

```text
 ! notepad.exe "$(wslpath -w ~/.aws/credentials)
```

**O que foi feito:** a mensagem foi como texto (espaço antes do `!` e sem a aspa final); reenviei o comando correto.

### P125 — 09/12/2026

```text
[comando executado por Sirlande com "!": notepad.exe "$(wslpath -w ~/.aws/credentials)]
/bin/bash: eval: line 2: unexpected EOF while looking for matching `"'
```

**O que foi feito:** apontei a aspa que faltava e dei uma alternativa sem aspas.

### P126 — 09/12/2026

```text
[comando executado por Sirlande com "!": notepad.exe "$(wslpath -w ~/.aws/credentials)"]
```

**O que foi feito:** credenciais do Lab novo salvas às 01h56. Conferi com uma chamada real ao EC2
(`describe-availability-zones`: 6 AZs), não com o `sts`. Clonei a tag `prova-p2-entrega` numa pasta limpa e segui a
seção 3 do Guia ao pé da letra (`tfvars` a partir do exemplo, `repo_ref = "feature/terraform-aws"`): `init`, `fmt`,
`validate` e **plan com 18 to add**. Depois iniciei o `apply`.

### P127 — 09/12/2026

```text
[comando executado por Sirlande com "!": o laço "aws configure get … | gh secret set … -R Sir-Jr/implement_Moodle" e "gh secret list"]
AWS_ACCESS_KEY_ID	2026-12-09T05:01:55Z
AWS_SECRET_ACCESS_KEY	2026-12-09T05:01:56Z
AWS_SESSION_TOKEN	2026-12-09T05:01:58Z
```

**O que foi feito:** secrets regravados depois das credenciais novas. Fechei e reabri a PR #1 (no mesmo commit da tag,
`7945f7f`): Terraform Plan, Validate Terraform e docker-lint passaram, com um comentário novo ("✅ ok", "Plan: 18 to
add") e nenhum número de conta no comentário nem no log. Atualizei no `entrega.md` os links do comentário
(`7540937980`) e do run (`48232923144`). No clone limpo da tag, o `apply` criou **18 recursos**; o Moodle respondeu às
02h15, e o `scripts/health-check.sh "$(terraform output -raw moodle_url)"` do Guia deu exit 0. **Com isso, o Guia de
avaliação foi executado inteiro a partir do clone da tag** (V06, item 3).

### P128 — 09/12/2026

```text
[Image #17]
```

(Image #17: Dashboard "Welcome, Admin!" em `ec2-100-54-139-162…/my/`, no ambiente criado a partir do clone da tag.)

**O que foi feito:** salvo como `e12-moodle-aws-clone-limpo.png` (evidência do processo, posterior à tag). Rodei
`terraform destroy` (**18 destruídos**), conferi pela AWS CLI que não sobrou nada e apaguei o clone, o `tfvars` e o tfstate.

### P129 — 09/12/2026

```text
1- essa branch separada faz sentido com o contexto da avaliação?
```

**O que foi feito:** respondi que, para a nota, é neutro, porque os links do `entrega.md` usam a tag. O que pesa é que
todo push na `feature/terraform-aws` com a PR #1 aberta roda o plan com os secrets do Lab (O43–O45). Mantive a
recomendação da branch separada e citei a alternativa de não enviar o registro até a nota.

### P130 — 09/12/2026

```text
o que impede de fazer o registro na branch que estamos trabalhando
```

**O que foi feito:** respondi que nada impede, desde que: (1) o push aconteça com o Lab válido, conferido por chamada
real ao EC2; (2) o último registro, depois da PR da disciplina, saia antes de o Lab expirar (~05h55); (3) depois disso,
a branch congele enquanto a PR #1 estiver aberta. A tag continua no commit entregue.

### P131 — 09/12/2026

```text
sim, seguimos na branch de trabalho
```

**O que foi feito:** decisão D26. Conferi o EC2 (02h31) e fiz o push do registro (`25afa83`) na `feature/terraform-aws`.
O plan da PR #1 rodou verde, o comentário `7540937980` foi atualizado ("✅ ok", "18 to add") e não apareceu nenhum
número de conta. **Entrega (E12):** commit `4fd3767 feat(prova2): entrega - Sirlande Martins (RA: 6325269)` na
branch `prova2/6325269` do fork da disciplina (a partir de `upstream/main`, só o `entrega.md`), push e **PR #420**
(https://github.com/AleTavares/devops_20262/pull/420), título `[Prova P2] RA: 6325269 - Sirlande Martins`: aberta,
sem conflito e com um único arquivo. Com este registro, a `feature/terraform-aws` **congela** enquanto a PR #1 estiver
aberta (D26).

## Erros e ocorrências

| # | Data | Etapa | Tipo | O que aconteceu | Causa | Correção / situação |
|:-:|---|:-:|---|---|---|---|
| O01 | 02/12 | E0 | ambiente | `docker.exe ps` falhou: daemon do Docker Desktop não encontrado | Docker Desktop fechado no Windows | **resolvido** 02/12: Docker Desktop iniciado pelo terminal com autorização de Sirlande (P02) |
| O02 | 02/12 | E0 | ambiente | `aws sts get-caller-identity` → `ExpiredToken` | credenciais do Learner Lab vencidas | **resolvido** (P31): credenciais renovadas por Sirlande no próprio terminal; `sts` ok |
| O03 | 02/12 | E0 | ambiente | `hypothesis` ausente: o `pytest` do template não roda | dependência não instalada | **resolvido** 02/12: instalado via `pip --target` (ver O07); 63 testes passam |
| O04 | 02/12 | E0 | ambiente | `graphviz` (`dot`) ausente | necessário para gerar o diagrama com ícones AWS | **resolvido** 02/12: Sirlande instalou num terminal próprio (opção A); `dot` 14.1.2 confirmado |
| O05 | 02/12 | E0 | pendência herdada | branch local `feature/terraform-aws` com 11 arquivos alterados e sem commit (preparação de 18/11) | trabalho anterior não validado | revisar na E0, junto com a E3–E5 |
| O06 | 02/12 | E0 | ferramenta | `checar.sh` acusou 12 ✖ no fork: valores de exemplo nos docs do template, link quebrado em `docs/architecture.md`, commits do upstream fora do padrão e cache do provider quebrado | conteúdo herdado do template, não dos arquivos novos | **resolvido** 02/12: `.checar-permitidos` (6 regex, cada exemplo conferido), link corrigido, `terraform init` refeito; o aviso dos commits do upstream some quando a branch tiver commits próprios (o `checar.sh` passa a olhar só `main..HEAD`) |
| O07 | 02/12 | E0 | ambiente | `pip install --user` recusado (PEP 668, Python do sistema "externally managed"); `python3 -m venv` criou o ambiente sem `pip` (falta `ensurepip`) | Python 3.14 da distribuição, sem `python3-venv` | usei `pip --target ~/.local/share/moodle-p2-pylib` + `PYTHONPATH`, sem `--break-system-packages`; venv incompleto apagado |
| O08 | 02/12 | E0 | ambiente | `sudo` exige senha: não consigo instalar o `graphviz` pelo `apt` | permissão de administrador | **resolvido** 02/12 por Sirlande (opção A) |
| O09 | 02/12 | E0 | ambiente | `! sudo apt install -y graphviz` falhou: "sudo: A terminal is required to authenticate" | o prefixo `!` roda sem TTY, então o `sudo` não consegue pedir a senha (minha instrução na resposta à P02 estava errada para este caso) | **resolvido** 02/12: Sirlande escolheu a opção A (terminal próprio) |
| O10 | 02/12 | E0 | ferramenta | o hook `pre-commit` bloquearia o primeiro commit: com `main` = HEAD, o `checar.sh` confere os últimos 20 commits, incluindo os 6 do upstream fora do padrão | base de comparação errada para um fork | **resolvido** 02/12: hook passa `--base upstream/main`; resultado "tudo certo", exit 0 |
| O11 | 02/12 | E1 | erro meu | 1ª versão do diagrama: o ícone de route table da biblioteca traz endereços `172.16.x` desenhados (contradiz a VPC `10.0.0.0/16`), um 2º ícone de RDS na us-east-1b sugeria um banco inexistente e as AZs saíram fora de ordem | escolha de ícones sem conferir a imagem | **resolvido** 02/12: conferi o PNG, troquei por ícones de subnet, rota virou rótulo da seta, 1b só com as subnets de reserva |
| O12 | 02/12 | E1 | erro meu | usei termos com gênero ("Autora", "usuária") nos documentos sem que isso tenha sido informado | suposição a partir do nome | **resolvido** 02/12: trocado por "Autoria" e pelo nome nos documentos de processo (prompts literais intocados) |
| O13 | 02/12 | E1 | achado técnico | a imagem `docker/Dockerfile` não lê `MOODLE_DATABASE_*` (não há entrypoint que gere o `config.php`); o banco é configurado no instalador web | template do professor | arquitetura prevê instalação CLI não interativa no `user_data.sh` (validar no apply, E7); a revisora (V01, item 3) achou que falta também a extensão PHP `pgsql` → O15 |
| O14 | 02/12 | E1 | pendência | link da AWS Pricing Calculator ainda não existe; os valores da tabela de custo são preços públicos On-Demand que eu conheço, **não conferidos na calculadora** | a calculadora exige navegador | **resolvido por decisão** (D06): custo baseado no orçamento de US$ 50 do Learner Lab, que o enunciado aceita; link da calculadora opcional |
| O15 | 02/12 | E1 | achado da revisora | o driver PostgreSQL do Moodle (`pgsql_native`) exige a extensão PHP `pgsql`; o `docker/Dockerfile` do template só instalava `pdo_pgsql` — o Moodle não conectaria ao banco nem localmente nem na AWS | template do professor | `pgsql` adicionada ao Dockerfile; **build ok** em 02/12 (`php -m` lista `pgsql` e `pdo_pgsql`); conexão real com o banco a validar na etapa do Docker local |
| O16 | 02/12 | E2 | ambiente / incerteza | o Kiro instalado é o "Kiro Crew", interface que eu não conheço; a disciplina ensinou o fluxo Spec do Kiro (requirements → design → tasks em `.kiro/specs/`). A sessão aberta aponta para uma pasta "workspace", não para o fork | produto/versão diferente do material da aula | **resolvido** 02/12: era o produto errado (P10); o indicado pelo professor é o Kiro IDE (kiro.dev). Nenhum prompt foi enviado ao Kiro Crew, nenhum crédito gasto |
| O17 | 02/12 | E2 | integridade | a busca por "kiro" nos materiais (P10) retornou, sem eu pedir, trechos de `entrega.md` de dois colegas (pastas `entregas/aula-11` e `entregas/aula-12`), que citam a falta da extensão `pgsql` e soluções deles | o `grep` incluiu a pasta `entregas/` | não abri os arquivos nem usei o conteúdo; a correção do `pgsql` já estava feita e commitada antes (`f0f5fc6`, achado da revisora no V01). Daqui em diante, as buscas no repositório da disciplina excluem `entregas/` |
| O18 | 02/12 | E2 | custo | o K01 (Spec com modelo Auto) consumiu ≈ 9,35 créditos, bem acima do que eu esperava ("poucos créditos") | o fluxo Spec gera 3 documentos longos (design com ~27 KB, incluindo seções que não pedimos, como testes Conftest/OPA) | replanejar: modelo mais barato nas execuções, prompts que pedem saída curta, juntar execuções num único script (D08) |
| O19 | 02/12 | E3 | **erro meu** (prompt) | após o K02 o `networking/main.tf` continuou intacto | hipóteses: (a) edição pendente de aprovação no modo Supervised; (b) meu prompt "responda só com o diff aplicado" foi ambíguo e o Kiro só exibiu o diff | **confirmado** (P23): o Kiro só leu arquivos e exibiu o diff — "responda só com o diff aplicado" foi lido como "mostre o diff". Custo do erro: 0,16 crédito. Corrigido no K02b; regra para os próximos prompts: pedir "grave no arquivo" e nunca "responda com o diff" |
| O20 | 02/12 | E3 | ferramenta | no K02b o Kiro (Haiku 4.5) declarou não ter ferramenta de escrita compatível com Windows/WSL e entregou o código para aplicação manual | não confirmada: no K01 (modelo Auto, agente Spec) a escrita em `.kiro/specs/` sobre o mesmo caminho `\\wsl.localhost` funcionou; a limitação pode ser do modelo/agente nesta conversa | **resolvido** (P25): com o modelo **Auto** o Kiro gravou o arquivo (K02c, 0,41 crédito) — a limitação era do Haiku 4.5 nesta conversa, não do caminho WSL. Custo total da tarefa 2: 0,76 crédito (K02 0,16 + K02b 0,19 + K02c 0,41) |
| O21 | 02/12 | E3 | ferramenta | o `main.tf` gravado pelo Kiro saiu com BOM UTF-8 no início e sem quebra de linha no fim: `terraform fmt -check` falhou (exit 3) | gravação feita pelo lado Windows | `terraform fmt` removeu o BOM e acrescentei a quebra final; conteúdo do Kiro inalterado. Lição: depois de toda gravação do Kiro, rodar `fmt -check` antes do commit |
| O22 | 02/12 | E3 | erro meu | escrevi "você mesma" na resposta à P24, de novo uma forma com gênero que eu não tinha como saber (já tinha sido corrigido em O12) | descuido | daqui em diante, formas neutras ("você", "pelo editor") |
| O23 | 02/12 | E5 | erro meu | ao renderizar o `user_data.sh` com `terraform console` dentro da pasta do módulo, o comando falhou (lock file) e o `shellcheck` rodou sobre um arquivo vazio, dando "exit=0" | não conferi a saída da renderização antes de ler o resultado | percebi pela mensagem de erro; refiz numa pasta temporária vazia: 128 linhas renderizadas, `shellcheck` 0 avisos. Lição: conferir o artefato antes de aceitar o "passou" |
| O24 | 02/12 | E5 | erro meu | ao apertar a `validation` de `db_password`, a substituição deixou uma `}` a mais e o `terraform validate` falhou | recorte de texto mal delimitado no script de edição | corrigido na hora; `validate` ok |
| O25 | 02/12 | E5 | achado técnico | `db_password` aceitava `$`, `'`, `` ` ``, `\` e `#`, que quebram o `.env` do Compose (`$` é interpolado) ou o shell | a regra anterior seguia só o RDS | `validation` restrita a letras, números e `!%*+,.:;=?^_~-` (testado) |
| O26 | 02/12 | E6 | erro meu (segurança) | gerei `plan.json` e `tfplan` no scratchpad para inspecionar o plano: os dois continham `db_password` e `moodle_admin_password` em texto puro | o Terraform não mascara variáveis no JSON nem no plano binário; eu só tinha conferido o `plan.txt` | apontado pela revisora (V03 item 8); arquivos apagados, varredura do scratchpad sem senhas, `.gitignore` cobre planos salvos. Nunca estiveram no repositório |
| O27 | 02/12 | E6 | erro meu | ao aplicar o item 7 do V03, o `%{http_code}` do curl quebrou o `templatefile` (diretiva de template) e o plan falhou; o `validate` não acusou | sintaxe `%{` reservada no templatefile | escapado como `%%{http_code}`; renderização + shellcheck + plan ok. Lição: depois de mexer no `user_data.sh`, sempre renderizar e rodar o plan |
| O28 | 02/12 | E7 | dado sensível | o print do resumo da EC2 (Image #13) trazia o número da conta AWS no "ARN da instância" | o console mostra o ARN completo | área do ARN coberta no PNG salvo (`e7-ec2-resumo.png`), conferida visualmente; o original fica só na pasta temporária da sessão |
| O29 | 02/12 | E8 | permissão | o cadastro dos 3 secrets via `gh secret set` (opção A, autorizada por Sirlande) foi negado pelo classificador de permissões do Claude Code ("Destructive or Unwanted Actions") | envio de credenciais a serviço externo exige ação do próprio usuário | não houve contorno; comando entregue para Sirlande rodar no próprio terminal |
| O30 | 02/12 | E8 | ferramenta / erro meu de diagnóstico | o push do commit `1898201` (que alterou `.github/workflows/terraform-plan.yml` em `feature/terraform-aws`) não disparou o workflow, embora o gatilho `push` com `branches: feature/**` e `paths` cubra o caso; eu atribuí isso ao bloqueio de workflows em forks, e a aba Actions não mostrou esse bloqueio | **causa não confirmada**; hipótese: nenhum workflow tinha rodado ainda no fork (nem o `docker-lint` com o push do Dockerfile em `f0f5fc6`), e o primeiro disparo manual "ativou" o Actions | o push seguinte disparou o plan normalmente (run `46962796938`) |
| O31 | 02/12 | E8 | defeito do template | `terraform-validate.yml` do template usa `hashFiles()` no `if` do job: o GitHub rejeita o arquivo e registra uma execução com falha a cada push (run `46962794001`) | `hashFiles` só é permitido nos steps | condição removida (o `terraform/` já existe), com comentário explicando; `workflow_dispatch` acrescentado ao validate e ao docker-lint |
| O32 | 02/12 | E8 | defeito do template | o `docker-lint.yml` (hadolint) reprovava o `docker/Dockerfile` do template: DL3008 (apt sem versão fixada) e 2× DL3059 (RUNs consecutivos); o hadolint reprova até em nível info | Dockerfile do template nunca tinha passado no lint (o workflow nunca tinha rodado no fork) | RUNs unificados; DL3008 ignorado só na linha do `apt-get`, com justificativa; hadolint local exit 0; build de verificação |
| O33 | 02/12 | E9 | achado | após a correção do Kiro, o volume local antigo `docker_moodle_data` (que guardava o código) passaria a ser montado em `/var/moodledata`, misturando código e dados | renomeação de volumes nomeados sem migração | **resolvido** (P55): os 3 volumes antigos removidos com OK de Sirlande; ambiente local recriado do zero |
| O34 | 02/12 | E9 | erro meu (premissa) | tratei o agente "Bug Fix" da tela New Session como o "Kiro Workflow `investigate`" do enunciado (P12); o Kiro tem um painel **Workflows** separado, desligado por padrão, com as recipes `feature-pipeline` e `investigate` | dedução pelo texto "investigate…" do agente, sem conferir os outros painéis | K04 mantido como uso real do Kiro (corrigiu um bug); evidência do Workflow refeita com a recipe `investigate` (K05). Custo do desvio: 0,52 crédito |
| O35 | 02/12 | E11 | erro meu | o 1º `HEALTHCHECK` usava a forma shell (`CMD curl … \|\| exit 1`) e o hadolint reprovou (DL3025); e escrevi no comentário do docker-lint "v2.12.x", quando o digest é do hadolint 2.15.1 | não rodei o hadolint antes de propor; versão presumida | JSON (`["sh","-c","…"]`) e comentário corrigido; hadolint exit 0 conferido com `--version` |
| O36 | 02/12 | E11 | aviso aceito | annotation do run: "Node.js 20 is deprecated… forced to run on Node.js 24" para checkout v4, configure-aws-credentials v4 e setup-terraform v3 | essas versões principais ainda declaram Node 20 | aceito: o job passa no Node 24 e o enunciado exige `configure-aws-credentials@v4`; atualizar as actions fica como evolução |
| O37 | 02/12 | — | erro meu (repetido) | escrevi "está preparada" na resposta à P71, forma com gênero que eu não tinha como saber — o mesmo erro do O12 e do O22 | descuido | corrigido na resposta seguinte; atenção redobrada às formas neutras |
| O38 | 08/12 | E11b | erro de procedimento | os 3 secrets do GitHub foram regravados com as credenciais **vencidas** (P79): o `~/.aws/credentials` ainda não tinha sido atualizado | o comando dos secrets lê o arquivo local; eu não pus a conferência (`sts get-caller-identity`) **antes** do envio | credenciais atualizadas e secrets regravados às 23h22 (P81). Lição: conferir as credenciais antes de qualquer envio |
| O39 | 08/12 | E11b | dado sensível | o 1º print do console do `sg-app` (P86) mostrava o número da conta no topo e no campo "Proprietário" | a tela inteira do console | print não salvo; refeito como recorte só da tabela de regras |
| O40 | 08/12 | E11b | erro meu | disse que "o RDS e a EC2 já foram removidos" durante o `destroy`, quando o RDS ainda estava sendo apagado | li a ordem das linhas do log, não o estado | corrigido na resposta seguinte; destroy completo (23) conferido pela AWS CLI |
| O41 | 08/12 | E11b | permissão | a revisora não conseguiu ler a pasta `entregas` nem o fork da disciplina (negado pela política do ambiente) | regra de não ler entregas de colegas | sem impacto: o enunciado e o modelo do `entrega.md` estão fora de `entregas` |
| O42 | 09/12 | E11b | erro meu | no 1º `docker compose up` do clone limpo, o `COMPOSE_PROJECT_NAME=teste-limpo` foi ignorado: os contêineres saíram como `docker-*`, reaproveitaram os volumes `docker_*` do ambiente local de Sirlande e recriaram os contêineres dele, que estavam parados | o `docker.exe` é um programa do Windows e não recebe as variáveis de ambiente do WSL | contêineres derrubados **sem `-v`** (volumes e dados intactos); teste refeito com `-p teste-limpo` (argumento de linha de comando). O ambiente local volta com `docker compose up -d` na pasta original |
| O43 | 09/12 | E12 | erro meu | disse que o push do `7945f7f` (só documentação) não dispararia nenhum workflow; o evento `pull_request` da PR #1 roda o Terraform Plan a cada push na branch, e o plan rodou às 01h32 com a sessão do Lab encerrada | o gatilho `pull_request` tem filtro `paths: terraform/**`, mas o GitHub aplica o filtro ao **diff inteiro da PR** contra a `main` (que inclui `terraform/`), não só ao último push | o V06 apontou; plan refeito com secrets novos, fechando e reabrindo a PR #1 no mesmo commit (✅, 18 to add). Lição: com PR aberta, todo push roda o plan, então as credenciais precisam estar válidas |
| O44 | 09/12 | E12 | erro meu (método) | conferi as credenciais com `aws sts get-caller-identity` (P109) e disse "credenciais OK", mas a sessão do Lab já tinha acabado: o `sts` responde mesmo assim, e o EC2 negava todas as chamadas (`UnauthorizedOperation`) | o `sts` não depende de permissões; o fim da sessão do Lab só bloqueia os serviços | passei a conferir com uma chamada real ao EC2 (`describe-availability-zones`) |
| O45 | 09/12 | E12 | dado sensível | o plan com erro (O43) sobrescreveu o comentário da PR #1 e gravou no log do run o **número da conta AWS e o usuário do Lab**, públicos no fork por ~17 min (01h33–01h50) | a mensagem de erro 403 da AWS traz o ARN do papel | com o OK de Sirlande (P123), comentário (com o histórico de edições) e run apagados; logs de todos os runs varridos, sem nenhum número restante. As credenciais daquela sessão já estavam revogadas |

## Decisões

| # | Data | Decisão | Quem decidiu | Motivo |
|:-:|---|---|---|---|
| D01 | 02/12 | Onde prova e template divergem, vale a prova (tabela na seção 6 do plano) | Sirlande (P04, aprovação do plano) | o enunciado da prova é o critério de correção |
| D02 | 02/12 | Spec do Kiro para o módulo `networking` | Sirlande (P03) | módulo com mais recursos e regras de segurança; o enunciado pede o mais complexo |
| D03 | 02/12 | Relatórios e pareceres commitados no fork em `docs/processo/` | Sirlande (P03) | transparência do processo |
| D04 | 02/12 | Plano aprovado, incluindo as recomendações R1–R15 da seção 5 (R4 e R11 testados na E4; R8 opcional na E8; R15 não adotada) | Sirlande (P04) | — |
| D05 | 02/12 | **Nenhum PR antes de 09/12/2026**, e a partir dessa data só com permissão explícita; pedido anterior será recusado | Sirlande (P05) | proteger a entrega única da prova |
| D06 | 02/12 | Custo estimado com base no orçamento de US$ 50 do Learner Lab; o link da Pricing Calculator deixa de ser obrigatório (o enunciado aceita os valores do Lab) | Sirlande (P06) | o ambiente real da prova é o Lab, com teto de gasto |
| D07 | 02/12 | Spec do K01 no modo **Spec** (fluxo padrão), não "Quick Spec" | recomendação do Claude; Sirlande executa | o enunciado exige o fluxo padrão com Requirements, Design e Tasks |
| D08 | 02/12 | Orçamento do Kiro após o K01 (≈ 40,5 créditos): 1 tarefa da Spec com Haiku 4.5; execução oficial única (Docker + pytest + plan) com Haiku 4.5; Workflow com Auto; ≈ 25 de reserva | Sirlande (P19) | a Spec custou 9,33, muito acima do previsto |
| D09 | 02/12 | Avisar com antecedência sempre que um prompt do Kiro exigir outro modelo | Sirlande (P18) | controle do gasto de créditos |
| D10 | 02/12 | E8 opção A: workflow com `pull_request` + `workflow_dispatch`; até 09/12 roda sem PR; no dia 09/12, com permissão, PR no fork para o comentário do plan | Sirlande (P37) | compatibilizar o enunciado com a regra D05 |
| D11 | 02/12 | OIDC não aplicado; documentado como evolução e risco residual no `architecture-design.md` | Sirlande (P42), por recomendação do Claude (P41) | Learner Lab bloqueia IAM; o enunciado exige secrets com session token |
| D12 | 02/12 | K03 (execução oficial pelo Kiro) não executado; execuções oficiais no terminal de Sirlande e no GitHub Actions | Sirlande (P60, ao aprovar o V04) | custo da Spec (9,33) e a prova não exige essas execuções pelo Kiro |
| D13 | 02/12 | Recomendações A1–A14 e B1–B11 aprovadas; A12 resolvido citando a D06; B6 (egress do `sg-app`) adiado para 09/12 com apply de teste | Sirlande (P60) | — |
| D14 | 02/12 | Commits da E11 ficam locais; push em 09/12 junto com os secrets renovados, para o plan rodar verde (e já com as tags novas) | Sirlande (P65) | evitar run vermelho por credenciais expiradas |
| D15 | 02/12 | Descrição do Kiro Workflow para o `entrega.md`: rascunho do Claude aprovado sem alterações (texto na P70) | Sirlande (P70) | — |
| D16 | 02/12 | Guia de avaliação como seção do README (não um `GUIA-AVALIACAO.md` separado), escrito depois das anotações de estudo | Sirlande (P73) | é a primeira página que o professor vê no GitHub; um arquivo a menos para manter coerente |
| D17 | 08/12 | **Seguir o enunciado**: `sg-app` com saída irrestrita; a restrição (B6) fica como evolução testada (patch em `docs/processo/evolucoes/`) | Sirlande (P84) | o enunciado diz "permite saída irrestrita"; o V05 classificou a divergência como bloqueante |
| D18 | 08/12 | Remover os 5 prints redundantes indicados no `V05-evidencias.md` | Sirlande (P96) | pasta mais limpa para a correção; ficam no histórico |
| D19 | 08/12 | Push em 08/12, com o Lab ativo e os secrets renovados (altera a D14) | Sirlande (P85) | erros no CI aparecem antes do dia da entrega |
| D20 | 08/12 | `gh repo set-default Sir-Jr/implement_Moodle` | Sirlande (P85) | o padrão era o repositório do professor (V05 item 6) |
| D21 | 09/12 | Push para o `upstream` desligado (`git remote set-url --push upstream DISABLED`) | Sirlande (P101) | evitar push acidental no repositório do professor |
| D22 | 09/12 | **Sem merge na `main`**: a solução fica na `feature/terraform-aws`, a PR no fork fica aberta só para o comentário do plan, a tag `prova-p2-entrega` vai no commit final e os links do `entrega.md` usam a tag ou o hash | Sirlande (P104) | o enunciado aceita outra branch (linha 235); PR e merge não têm volta |
| D23 | 09/12 | Não repetir o apply na AWS a partir do clone limpo | Sirlande (P106), por recomendação do Claude | o mesmo Terraform já foi aplicado em 02/12 e 08/12; o clone limpo cobriu testes, `validate` e Docker |
| D24 | 09/12 | PR (fork ou disciplina) só depois de o passo a passo do professor rodar inteiro num `git clone` limpo | Sirlande (P97) | o professor avisou que PR aberta não tem volta e que a correção roda na máquina dele |
| D25 | 09/12 | Refazer a verificação completa na AWS a partir de um clone limpo da tag (anula a D23 para este teste) e corrigir a PR #1 fechando e reabrindo, sem commit novo nem mover a tag | Sirlande (P123) | o V06 reprovou o check vermelho; o teste completo torna verdadeira a frase "executei o Guia de avaliação inteiro" |
| D26 | 09/12 | Registro do processo depois da tag na própria `feature/terraform-aws` (não numa branch separada), com push só com o Lab válido (conferido no EC2) e antes de ~05h55; depois do último registro, a branch congela enquanto a PR #1 estiver aberta | Sirlande (P131) | um só lugar para o histórico; o risco do O43–O45 é controlado pela ordem dos passos |

## Pareceres da revisora

| Parecer | Etapa | Veredito | Decisão de Sirlande |
|---|:-:|---|---|
| V01 | E1 | APROVADO COM AJUSTES (0 bloqueia, 8 ajuste, 6 sugestão); 13 itens aplicados, 1 em parte | aceito (P08) |
| V02 | E2 | APROVADO COM AJUSTES (0 bloqueia, 9 ajuste, 3 sugestão); 12 aplicados como ajuste manual na Spec | aceito (P19) |
| V03 | E3–E6 | APROVADO COM AJUSTES, pode seguir para o apply (0 bloqueia, 4 ajuste, 6 sugestão); 10 aplicados | aceito (P32) |
| V04 | E11 | APROVADO COM AJUSTES, nada bloqueia a entrega (0 bloqueia, 9 ajuste, 7 sugestão); 11 aplicados, 1 com Sirlande (prints), 4 agendados | aceito (P60) |
| V05 | E11b | APROVADO COM AJUSTES (1 bloqueia, 8 ajuste, 4 sugestão) + 12 perguntas preparatórias respondidas (R1–R12); revisão das evidências em `V05-evidencias.md` | aceito com mudanças: item 1 pela D17 (P84), prints pela D18 (P96) |
| V06 | E12 | REPROVADO (1 bloqueia: plan vermelho na PR #1 e número da conta exposto, O43–O45) → **APROVADO** na reverificação, depois das correções (D25); 3 sugestões novas: push com a PR aberta roda o plan, causa do O43 corrigida, contagem do destroy acrescentada | aceito (P123) |
