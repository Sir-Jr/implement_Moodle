# Relatório da sessão Kiro — Prova P2 (parte prática)

> Prompts usados no Kiro, **escritos antes** pelo Claude e colados literalmente por Sirlande.
> Depois de cada execução, registrar: o que o Kiro respondeu (resumo fiel), erros e o que foi
> ajustado manualmente e por quê (exigência do Entregável 5). Dados sensíveis nunca entram aqui.

## Steering (carregado em toda chamada; manter curto)

Arquivo `.kiro/steering/projeto.md` (fica fora do Git; só `.kiro/specs/` é versionado):

```markdown
# Projeto: Moodle na AWS (Learner Lab), prova P2
- Fonte da verdade da arquitetura: docs/architecture-design.md. Não contradiga esse documento.
- Região us-east-1. Não crie recursos IAM; use iam_instance_profile = "LabInstanceProfile".
- Terraform >= 1.5, provider aws ~> 5.0, módulos em terraform/modules/{networking,compute,database}.
- Nunca escreva senhas, chaves ou tokens em arquivos. Credenciais só por variável sensível.
- Não altere arquivos fora do que a tarefa pedir. Responda de forma curta: resultado + exit code.
```

## Prompts planejados

| ID | Etapa | Modo | Objetivo | Estado |
|---|:-:|---|---|---|
| K01 | E2 | Spec | Spec do módulo `networking` a partir da arquitetura (D02) | **executado** |
| K02 | E3 | Spec → Start task | executar a **tarefa 2** da Spec (VPC + data source de AZs), modelo Haiku 4.5 | **executado** (K02 → K02b → K02c) |
| K05 | E9 | **Workflow → recipe `investigate`** | diagnóstico read-only do Docker local (por que o Moodle local não conecta sozinho ao PostgreSQL), modelo Auto | **executado** |
| K03 | E6/E10 | Vibe | execução oficial única: `scripts/validar.sh tudo` (Docker, pytest, fmt, validate, plan), Haiku 4.5 | **não executado** (D12): as execuções oficiais foram feitas no terminal de Sirlande e no GitHub Actions |
| K04 | E9 | Bug Fix (agente) | investigar e corrigir os volumes trocados no `docker/docker-compose.yml` local (achado do V03, item 9), modelo Auto | **executado** |

## K05 — Kiro Workflow `investigate` (E9)

Modelo **Auto**, modo **Default** (sem agente built-in), sessão nova, com `kiroAgent.workflows.enabled` ligado. Disparado
pelo chat (opção B). **Texto efetivamente enviado** (confirmado por Sirlande na P68 do relatório do Claude):

```text
Rode o workflow investigate com este objetivo: investigar, sem alterar nenhum arquivo, por que o Moodle do ambiente local (docker/docker-compose.yml e docker/Dockerfile) não se conecta sozinho ao PostgreSQL ao rodar docker compose up -d: o contêiner recebe MOODLE_DATABASE_HOST, MOODLE_DATABASE_USER e as demais variáveis pelo .env, mas o Moodle abre o instalador web. Verificar se o Dockerfile tem entrypoint ou gera o config.php, quais extensões PHP o driver pgsql exige e como o compose passa as variáveis. Relatório em até 8 linhas: causa raiz, evidências (arquivo:linha) e correção recomendada para o ambiente local.
```

Resultado: run `investigate-moodle-postgres-connection` (agente `wf-planner`, 1 passo), relatório em
`.agents/tasks/investigate-moodle-postgres.md`; avaliação na linha K05 da tabela de execuções.

## K04 — Agente Bug Fix nos volumes do compose local (E9) — não é um Kiro Workflow (ver O34)

**Antes de tudo: selecione o modelo `Auto` (1,0x)** — a execução vira evidência avaliada (Kiro Workflow, 7%). *(Texto original do prompt; o K04 acabou não sendo o Kiro Workflow: ver O34 e K05.)*

**Como usar:** no Kiro, **New Session** → agente **Bug Fix** ("Structured bug-fix workflow: investigate…"). Cole o
texto abaixo. Aprove as fases que ele pedir; aprove a edição só se o arquivo for `docker/docker-compose.yml`.
Tire prints do workflow **em execução** e **concluído** (fases visíveis).

```text
Investigue e corrija este problema: em docker/docker-compose.yml os nomes dos volumes estão trocados em relação ao conteúdo (moodle_data monta /var/www/html, que é o código, e moodle_www monta /var/moodledata, que são os dados). A referência correta está em docker/docker-compose.aws.yml (moodle_code → /var/www/html e moodle_data → /var/moodledata). Altere somente docker/docker-compose.yml, mantendo as linhas "# TODO:" e o restante do arquivo. Não rode docker. Grave a alteração no arquivo e, no final, responda em até 5 linhas: causa, correção e impacto para quem já tem volumes locais.
```

**Depois:** me avise e mande o saldo de créditos (antes: 10,64 / 50). Eu confiro o diff, rodo o pytest e o
`docker compose config`, e a descrição de 2–5 linhas para o `entrega.md` sai do que o workflow realmente fez.

## K02 — Executar a tarefa 2 da Spec `networking` (E3)

**Antes de tudo: troque o modelo para `Claude Haiku 4.5` (0,4x)** no seletor do rodapé do chat. A tarefa é pequena e
mecânica (um data source e um recurso), não precisa do Auto (1,0x).

**Como usar:** abra `.kiro/specs/networking/tasks.md` no Kiro. Acima da tarefa **2** ("Implementar VPC e data source de
AZs") clique em **Start task**. Se o Kiro abrir o chat pedindo instrução, cole:

```text
Execute somente a tarefa 2 de .kiro/specs/networking/tasks.md, editando apenas terraform/modules/networking/main.tf. Mantenha no arquivo as linhas "# TODO:" das tarefas ainda não feitas (o teste test_todo_comments exige pelo menos um "# TODO:"). Não rode terraform, não gere documentação, responda só com o diff aplicado.
```

**Supervised:** aprove a edição só se o arquivo for `terraform/modules/networking/main.tf`. **Não** use "Run All Tasks".

**Depois:** me avise e mande o saldo de créditos (antes: 9,5 / 50). Eu confiro o código (`fmt`, `validate`, aderência à
Spec), marco o que for ajuste manual e sigo com as tarefas 3 a 8.

**Texto efetivamente enviado** (Image #6 da sessão Claude, P21 — Sirlande acrescentou "Abra .kiro/specs/networking/tasks.md," no início, pelo chat):

```text
Abra .kiro/specs/networking/tasks.md, Execute somente a tarefa 2 de .kiro/specs/networking/tasks.md, editando apenas terraform/modules/networking/main.tf. Mantenha no arquivo as linhas "# TODO:" das tarefas ainda não feitas (o teste test_todo_comments exige pelo menos um "# TODO:"). Não rode terraform, não gere documentação, responda só com o diff aplicado.
```

## K02b — Reenvio corrigido da tarefa 2 (E3)

Modelo: **Claude Haiku 4.5** (mesmo do K02). Motivo do reenvio: o K02 pedia "responda só com o diff aplicado" e o Kiro
apenas exibiu o diff (O19, erro do prompt).

```text
Grave agora no arquivo terraform/modules/networking/main.tf o código da tarefa 2 que você mostrou, com uma mudança: a tag Name deve ser "${var.project_name}-vpc" (não o texto literal). Use a ferramenta de edição de arquivo; não apenas mostre o código. Mantenha as linhas "# TODO:" restantes. Não rode terraform. Responda em uma linha qual arquivo foi alterado.
```

## K01 — Spec do módulo `networking` (E2)

**Como usar:** no Kiro, abra a pasta do fork, clique em **Spec** (não Vibe) e cole o texto abaixo. O Kiro gera as três
fases em sequência e pede aprovação em cada uma. Para gastar pouco: leia cada fase e, se estiver de acordo com o
`docs/architecture-design.md`, responda só `aprovado, siga`. Se algo divergir, **não peça reescrita no Kiro**: aprove,
e eu corrijo a divergência aqui e registro o ajuste manual (o enunciado pede exatamente esse relato).

```text
Crie a Spec do módulo Terraform networking em .kiro/specs/networking/ (requirements.md, design.md, tasks.md).
Fonte única: docs/architecture-design.md, seções "Decisões de Design", "VPC", "Subnets", "Internet Gateway e Route Table", "Security Group — EC2", "Security Group — RDS" e "Outputs da raiz"; variáveis atuais em terraform/modules/networking/variables.tf.
Requirements: critérios de aceitação no formato EARS, incluindo restrições do Learner Lab (us-east-1, nenhum recurso IAM), regra SSH 22 criada só quando ssh_allowed_cidr não for vazio (validation recusando 0.0.0.0/0), sg-db sem regra de egress, e os outputs vpc_id, public_subnet_ids, private_subnet_ids, ec2_security_group_id, rds_security_group_id.
Design: CIDRs, AZs (data source aws_availability_zones), route tables e nomes exatamente como no documento.
Tasks: de 5 a 8 tarefas pequenas, cada uma ligada aos requisitos. Não implemente código agora e não altere nada fora de .kiro/specs/networking/.
```

**Depois:** me avise quando as três fases estiverem aprovadas. Eu leio os arquivos, comparo com a arquitetura,
registro aqui o que o Kiro gerou e o que precisou de ajuste, e a revisora emite o V02. Tire um screenshot da tela final
da Spec (as três abas) — serve de evidência extra do Entregável 5.

## Execuções

| ID | Data | Resultado | Erros | Ajustes manuais e por quê |
|---|---|---|---|---|
| K01 | 02/12 | Spec `networking` gerada: requirements (11 requisitos EARS), design (~27 KB), tasks (8, nenhuma executada). Modelo Auto, agente Spec → Build a Feature → Requirements. Créditos: 0,15 → 9,5 (≈ 9,35) | nenhum na execução; 4 erros técnicos no conteúdo (egress padrão atribuído ao Terraform, `revoke_rules_on_delete` mal justificado, validation que aceitava `/0`, "`validate` avalia a validation") | 12 itens do V02, consolidados nas linhas 1–9 de "Ajustes manuais" no `design.md` |
| K02 | 02/12 | nenhuma alteração gravada em `networking/main.tf`; créditos 9,50 → 9,67 (0,17) | o Kiro só leu `tasks.md` e `main.tf` e **exibiu** o diff (0,16 crédito); nada foi gravado — causa: prompt ambíguo do Claude (O19) | substituído pelo K02b |
| K02b | 02/12 | o Kiro gerou o `main.tf` da tarefa 2 (com `${var.project_name}-vpc`), mas **não gravou**: "não possuo ferramenta de escrita compatível com Windows/WSL" (0,19 crédito) | limitação de ferramenta (O20) | substituído pelo K02c |
| K02c | 02/12 | modelo **Auto**; texto de Sirlande: "tente fazer novamente, se a limitação persistir eu mesmo faço." → "main.tf gravado com sucesso" (3 tool calls, 0,41 crédito) | arquivo com BOM e sem quebra final (O21) | `terraform fmt` + quebra de linha final; código igual ao do Kiro. Tarefa 2 marcada `[x]` |
| K04 | 02/12 | agente **Bug Fix**, modelo Auto: leu os dois compose, aplicou a troca (1ª tentativa por regex no PowerShell deixou `moodle_www` na declaração global; o próprio Kiro detectou e corrigiu), resumo em 5 linhas (causa, correção, impacto: `docker compose down -v`). Créditos 10,64 → 11,16 (0,52) | nenhum no resultado final | nenhum ajuste: diff conferido (sem BOM, `# TODO` mantido), pytest 65, `docker compose config` ok |
| K05 | 02/12 | **Kiro Workflow** `investigate` (run `investigate-moodle-postgres-connection`, agente `wf-planner`, 1 passo, read-only), modelo Auto, modo Default; relatório em `.agents/tasks/investigate-moodle-postgres.md`; 0,62 crédito (wf-planner) + 0,1 (orquestrador) — pelo contador, 11,16 → 11,95 (0,79); nenhum arquivo do projeto alterado | 2 afirmações erradas no relatório: "o volume nomeado vazio apaga `/var/www/html` na primeira subida" (falso: o Docker copia o conteúdo da imagem para volume nomeado vazio; o deploy na AWS da E7 subiu com esse volume) e "o `COPY` do Dockerfile é anulado" (não há `COPY`; o Moodle vem de `curl` num `RUN`) | correção recomendada (ENTRYPOINT com `install.php` e `wwwroot=localhost:8080`) **não adotada**: a mesma imagem roda na EC2 e seria instalada com o endereço errado; o install rodaria como root no dataroot. Causa raiz aceita (igual ao O13); instalação CLI sob demanda mantida |
