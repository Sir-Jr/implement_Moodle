# Parecer V05-evidências — 08/12/2026

- **Alvo:** os 27 PNGs em `docs/img/evidencias/` (e7-\*, e8-\*, e9-\*, e10-\*, e11-\*): o que é necessário, o que é redundante e o que falta para a E12 (`entrega.md`).
- **Estado conferido:** branch `feature/terraform-aws`, HEAD `b1896ab`. No `origin` há 23 PNGs. Os 4 `e11-*` só existem nos commits locais (ainda sem push).
- **Veredito:** o conjunto **cobre todos os campos de screenshot do modelo do `entrega.md`**. Nenhum print expõe dado sensível: o número da conta aparece mascarado no `e7-ec2-resumo` e a senha só aparece como pontos no `e10-moodle-local-login`. Há **12 prints redundantes** e **1 irrelevante**, mas nenhum deles atrapalha a correção. A recomendação é remover só os 4 prints locais sem barra de endereço e o `e11-actions-lista`. O resto fica, porque não pesa e os relatórios o citam. As lacunas reais são três: (1) execução do `health-check.yml`, (2) comentário do plan na PR e plan com a contagem final (22/23), (3) `docker compose ps` desatualizado em relação ao d5b04d0.

## Verificações feitas

- **Enunciado** (`devops_20262/provas/prova-segundo-bimestre-pratica.md`), lido inteiro. Os pedidos explícitos de print são: §2 "screenshot do Moodle rodando localmente com o status dos containers"; §3 "Capture screenshots de cada validação" (`fmt -check`, `validate`, `plan`); §5 "screenshot do workflow executando com sucesso na aba Actions"; §6 "screenshot da interface do Kiro mostrando o workflow em execução ou concluído"; §7/"Onde ficam as evidências": "Resultado do `pytest -v` → screenshot". O modelo do `entrega.md` tem **6 campos de screenshot**: Moodle em localhost:8080; `terraform validate`; `terraform plan` sem erros; execução no GitHub Actions ("screenshot **ou link**"); Kiro Workflow; `pytest -v`.
- **Rubrica do template** (`implement_Moodle/docs/evaluation-rubric.md`), lida inteira. Ela não pede prints, mas pontua o que os prints podem reforçar: Moodle acessível via DNS público (cat. 2, nível Avançado), os 4 workflows executados, incluindo o `health-check.yml` via `workflow_dispatch` com exit 0 (cat. 3, 2 pts), SG do RDS restrito ao SG da EC2 e `publicly_accessible = false` (cat. 5). O repositório da disciplina não tem rubrica própria da P2: a busca com `--exclude-dir=entregas` não achou nenhuma.
- **Abri os 27 PNGs** com a ferramenta de imagem e descrevi cada um na tabela abaixo.
- **Referências:** `grep -rn '<nome>' README.md docs/ .kiro/`. O README cita só a **pasta** `docs/img/evidencias/` (linhas 12 e 57) e nenhum arquivo pelo nome. Todas as citações por nome são **texto entre crases** em `docs/processo/relatorio-claude.md` e `docs/processo/pareceres/V04.md`, nunca link Markdown. Remover um PNG não quebra nenhum link clicável, só deixa uma menção histórica apontando para um arquivo que não existe mais.
- **Não verificado:** não rodei terraform, docker nem `gh`. O estado do apply de teste de hoje não foi visto.

## Tabela dos 27 prints

Legenda da classificação: **OBR** = obrigatório; **COMP** = complementar útil; **RED** = redundante; **IRR** = irrelevante.

| # | Arquivo | O que mostra | Classif. | Critério do enunciado | Referenciado em | Recomendação |
|:-:|---|---|:-:|---|---|---|
| 1 | `e7-ec2-lista.png` | Console EC2: 1 instância `moodle-challenge-app`, Executando, `t3.micro`, 3/3 verificações, us-east-1a | RED | Compute (EC2 `t3.micro`) | nenhum | **manter**, mas não linkar. O `e7-ec2-resumo` já mostra tudo, menos o "3/3 verificações" |
| 2 | `e7-ec2-resumo.png` | Resumo da EC2: `t3.micro`, Executando, subnet `moodle-challenge-public-a`, função IAM **LabRole**, IMDSv2 Required; ARN com "[conta oculta]" | COMP | Compute: `LabInstanceProfile`, subnet pública, `t3.micro` | V04:69-70; relatório-claude:926 (O28, máscara da conta) | **manter**. IP/DNS públicos são da AWS e efêmeros (ambiente destruído), não são IP pessoal |
| 3 | `e7-moodle-aws-dashboard-admin.png` | Moodle "Welcome, Admin!" com a barra de endereço no DNS público da EC2 (`/my/`) | COMP | Compute: "`user_data.sh` sobe o Moodle no boot"; rubrica cat. 2 "Moodle acessível via DNS público" | relatório-claude:423 | **manter**. É o melhor print do Moodle na AWS (02/12, código anterior ao B6) |
| 4 | `e7-moodle-aws-home.png` | Página inicial "Moodle Challenge" (deslogado) no DNS público | RED | idem | nenhum | manter (tem barra de endereço, é inequívoco), não linkar. Mesmo fato do #3 |
| 5 | `e7-moodle-aws-login.png` | Tela de login vazia no DNS público (`/login/index.php`) | RED | idem | nenhum | manter, não linkar. Mesmo fato do #3 |
| 6 | `e7-rds-lista.png` | Console RDS: `moodle-challenge-db`, Disponível, PostgreSQL | RED | Database | nenhum | manter, não linkar. O #7 tem as mesmas informações e mais |
| 7 | `e7-rds-resumo.png` | Resumo do RDS: Disponível, `db.t3.micro`, PostgreSQL, us-east-1a, 0 conexões | COMP | Database (`db.t3.micro`, PostgreSQL) | V04:75 | **manter**. Não mostra versão 15, "Acessível publicamente: Não" nem o subnet group (ver Lacunas, L4) |
| 8 | `e8-actions-antes-da-correcao.png` | Actions com 3 runs: Terraform Plan #1 e #2 ✅, **Terraform Validate #1 ❌** (o validate do template) | COMP | Workflows (transparência: falha do template antes da correção 1b5f0d8) | relatório-claude:542 | **manter** pelo valor de "antes/depois". A falha continua visível no #10 |
| 9 | `e8-actions-validate-corrigido.png` | Actions com 5 runs: Validate #2 ✅ e Docker Lint #1 ❌ | RED | Workflows | relatório-claude:560 | manter (citado; estado intermediário), não linkar. Tudo aparece no #10 |
| 10 | `e8-actions-depois-da-correcao.png` | Actions com 7 runs: Plan #1/#2 ✅, Validate #2 ✅, Docker Lint #2/#3 ✅ (e as falhas #1 visíveis) | **OBR** | §5 "screenshot do workflow executando com sucesso na aba Actions"; campo E4 | relatório-claude:679; V04:92 | **manter e linkar** no campo E4. Mostra 3 dos 4 workflows verdes |
| 11 | `e9-kiro-bugfix-concluido.png` | Sessão "Bug Fix" do Kiro concluída (renomeação dos volumes `moodle_code`/`moodle_data`); o painel Workflow Runs ainda pede "Enable in settings" | COMP | Kiro (uso real e consciente, §6 "relate o que foi gerado") | relatório-claude:604 | manter. **Não** serve como print do Kiro *Workflow*, porque é uma sessão de agente, não um workflow |
| 12 | `e9-kiro-recipe-investigate.png` | Receita `investigate` aberta (1 step, `wf-planner`); "No workflows yet" | RED | Kiro Workflow | relatório-claude:630; V04:95 | manter (citado), não linkar. A visão geral da receita também aparece no #13 |
| 13 | `e9-kiro-workflow-investigate-concluido.png` | Painel "COMPLETED (1) investigate-moodle-postgres ✓"; Workflow report "Completed at 7:40PM" com causa raiz (sem ENTRYPOINT; volume sobrescreve o código) | **OBR** | §6 "screenshot do Kiro Workflow em execução ou concluído"; campo E5 | relatório-claude:644, 665; V04:18, 95 | **manter e linkar** no campo E5. O topo vem um pouco cortado (tooltip "Search"), mas está legível |
| 14 | `e9-kiro-workflows-habilitado.png` | Settings do Kiro: `kiroAgent.workflows.enabled` marcado e aviso "Reload Window" | IRR | nenhum (é configuração, não uso) | relatório-claude:616 | manter (citado no relatório, não custa nada), **não linkar** |
| 15 | `e10-docker-compose-ps.png` | `docker.exe compose ps`: `docker-db-1` Up (healthy) 5432; `docker-moodle-1` Up, **`0.0.0.0:8080->80`**, sem healthcheck | **OBR** | §2 "status dos containers"; campo E1 | relatório-claude:722; V04:60, 62, 135 | **substituir** (novo arquivo, ver Prints novos). Foi capturado antes do d5b04d0: o compose final publica em `127.0.0.1:8080` e tem `HEALTHCHECK`. Manter o antigo como histórico |
| 16 | `e10-moodle-local-dashboard-admin.png` | Dashboard "Hi, Admin!" com barra de endereço **`localhost:8080/my/`** | **OBR** | §2 e campo E1 "Moodle em localhost:8080" | V04:60, 135 | **manter e linkar**. Tem dois pop-ups por cima, do gerenciador de senhas e o "Expand to explore", mas não comprometem a leitura |
| 17 | `e10-moodle-local-home.png` | Home "Moodle Challenge" **sem barra de endereço** | RED | E1 | V04:40 (como problema) | **remover**: idêntico ao #4 e não prova `localhost` |
| 18 | `e10-moodle-local-login.png` | Login com `admin` e a senha mascarada, **sem barra de endereço** | RED | E1 | nenhum | **remover**: igual ao #5, não prova `localhost`, e a senha mascarada é exposição desnecessária |
| 19 | `e10-moodle-local-meus-cursos.png` | "My courses / No courses", **sem barra de endereço** | RED | E1 | V04:40 (como problema) | **remover**: não acrescenta nada ao #16 |
| 20 | `e10-moodle-local-perfil-admin.png` | Perfil "Admin User" em `localhost:8080/user/profile.php` (e-mail `admin@example.com`, IP `172.18.0.1` da bridge do Docker) | RED | E1 | V04:60 | manter (tem a URL e é citado), não linkar. Nada sensível: o e-mail é fictício e o IP é interno |
| 21 | `e10-moodle-local-site-administration.png` | "Site administration", **sem barra de endereço** | RED | E1 | V04:40 (como problema) | **remover**: não prova `localhost` e não acrescenta nada ao #16 |
| 22 | `e10-pytest-v-parte1.png` | Comando `python3 -m pytest -v` em `tests/`, cabeçalho, "collected 65 items", testes de 1% a 58% PASSED | **OBR** | §7 "testes passando" e "Resultado do `pytest -v` → screenshot"; campo E6 | relatório-claude:722 | **manter e linkar** junto com o #23 |
| 23 | `e10-pytest-v-parte2.png` | Testes de 35% a 100% PASSED e "**65 passed in 0.53s**" | **OBR** | idem; campo E6 | relatório-claude:723 | **manter e linkar** (é o print principal do campo). Sobrepõe-se ao #22 entre 35% e 58%, o que é aceitável |
| 24 | `e11-actions-lista.png` | Actions com os mesmos 7 runs do #10 (horários absolutos) | RED | E4 | **nenhum** | **remover**: duplica o #10, não é citado em lugar nenhum e ainda não foi publicado (só no commit local b1896ab) |
| 25 | `e11-actions-plan-actions-por-sha.png` | Job "Terraform Plan" (succeeded, 17s): download das 4 actions **fixadas por SHA**, steps Checkout → Credenciais → Setup → Init → Validate → Plan, início do plan | COMP | §5 itens 1–5 do `terraform-plan.yml`; §7 boas práticas | V04:123; relatório-claude:770 | **manter**. Bom como segundo print do campo E4, porque mostra os passos pedidos |
| 26 | `e11-actions-terraform-plan.png` | Fim do plan no CI: "**Plan: 18 to add, 0 to change, 0 to destroy**", outputs; steps "Comentar o plan na PR" e "Falhar se o plan deu erro" **pulados** | **OBR** | §3 "screenshot `terraform plan` sem erros"; campo E2 | V04:123; relatório-claude:793 | **manter** até haver substituto. Depois do B6 a contagem final é 22/23. Com o plan da PR de 09/12, linkar o novo como principal (ver L2) |
| 27 | `e11-terraform-fmt-validate.png` | `terraform fmt -check -recursive && terraform validate && echo exit=$?` → "Success! The configuration is valid." e `exit=0` | **OBR** | §3 "screenshot de cada validação" (`fmt` e `validate`); campo E2 | V04:28, 123; relatório-claude:770 | **manter e linkar**. O `&&` com `exit=0` prova que o `fmt -check` passou, mesmo sem mensagem própria |

**Totais:** obrigatório **8** · complementar útil **6** · redundante **12** · irrelevante **1** = 27.

**Dados sensíveis:** nenhum encontrado. O ARN da conta está mascarado (#2), a senha aparece só mascarada (#18), o IP é interno do Docker (#20) e o IP/DNS da EC2 são da AWS, efêmeros e de um ambiente já destruído. Nos prints de terminal aparecem o usuário e o host locais (`sirla@SM`) e caminhos de pasta, o que não é sensível. **Legibilidade:** todos estão legíveis. Os #16 (pop-ups) e #13 (topo cortado) são os menos limpos, mas não precisam de recorte.

### Sobre remover

- **Por que remover só 5:** os 4 `e10-moodle-local-*` sem barra de endereço são, visualmente, idênticos aos prints da AWS (#4 e #5). Um corretor que abra a pasta não consegue saber de onde vieram, e esse é um problema real de clareza, não só de volume. O `e11-actions-lista` é uma cópia exata do #10 e ninguém o cita.
- **O que remover não resolve:** os PNGs continuam no histórico do Git. Os `e10-*` já estão no `origin` (bf6ae86). O `e11-actions-lista` está no commit local b1896ab, que vai ser publicado no próximo push. Remover deixa a pasta mais limpa, mas não apaga nada.
- **Links:** nenhum dos 5 é link Markdown. Só o V04:40 menciona 3 deles, como texto e justamente para apontar o problema. Não há link para corrigir.
- **Alternativa sem remover:** deixar tudo e simplesmente não linkar os redundantes no `entrega.md`. Também é aceitável, porque o professor avalia pelos links. A remoção é opcional e só faz sentido num commit `docs:` próprio, com o OK de Sirlande.
- **Antes/depois:** o `e8-actions-antes-da-correcao` fica, pelo valor de transparência (falha do template → correção).

## Lacunas

| # | Evidência que falta | Base | Gravidade | Como fechar |
|:-:|---|---|:-:|---|
| L1 | **Execução do `health-check.yml`** (`workflow_dispatch` com `moodle_url`, exit 0). O workflow aparece na barra lateral do Actions, mas nunca rodou | Rubrica do template, cat. 3 (2 pts); V05 item 7 | **alta** (hoje é a única oportunidade, porque não há apply previsto para 09/12) | Disparar hoje, antes do `destroy`, e capturar o run (ver Prints novos, P4) |
| L2 | **Comentário do plan na PR** e plan com a contagem do código final. No #26, o step "Comentar o plan na PR" foi pulado porque não havia PR, e a contagem é 18, contra 22/23 depois do B6 | §5 item 6 ("saída publicada como comentário na PR"); plano E8 "job verde no PR com o comentário do plan"; V05 item 4 | **alta** (é requisito explícito do workflow) | 09/12: abrir a PR **no fork** (`-R Sir-Jr/implement_Moodle`), capturar o comentário do plan e linkar o comentário (URL) mais o print no campo E2/E4 |
| L3 | **`docker compose ps` atual**: o #15 mostra `0.0.0.0:8080` e o `moodle` sem `(healthy)`, mas o compose commitado (d5b04d0) publica em `127.0.0.1:8080` e tem healthcheck | §2 "status dos containers"; coerência com o commit final | média | Sirlande recaptura com o compose final (ver Prints novos, P6) |
| L4 | **RDS privado em print**: nenhum print mostra "Acessível publicamente: Não", a versão 15 nem o subnet group em 2 AZs | Database (§3) e rubrica cat. 5. O enunciado não pede print disso, porque o código é a evidência | baixa | P3 hoje, se der tempo |
| L5 | **Regras dos SGs em print**: nenhum print mostra o `sg-app` nem o `sg-db` | Networking (§3); rubrica cat. 5 (SG do RDS restrito ao SG da EC2). Também não é exigido em print | baixa/média (vira prova da divergência "saída irrestrita" do V05 item 1) | P2 hoje |

Não são lacunas: o `terraform plan` local. O campo pede "Screenshot `terraform plan` sem erros", e o do CI (#26) atende. O `fmt` também não é lacuna, porque está no #27. Os workflows `terraform-validate` e `docker-lint` estão verdes no #10.

## Prints novos de hoje (recomendados)

O prefixo é `e11b-`, que é a etapa de hoje no V05. Manter o padrão `eN-assunto-detalhe.png`, em minúsculas e sem acentos.

| # | Nome sugerido | O que capturar | Útil? | Cuidados |
|:-:|---|---|:-:|---|
| P1 | `e11b-moodle-aws-dashboard.png` | **Um** print do Moodle logado, com a barra de endereço mostrando o DNS público da EC2 | **sim**: prova que o código final, com a saída do `sg-app` restrita (B6), ainda sobe o Moodle no boot. Os `e7-moodle-aws-*` são de 02/12, código anterior | Não repetir home e login (os e7 já têm). Fechar pop-ups antes |
| P2 | `e11b-sg-app-regras.png` (ou `-entrada.png` e `-saida.png`) | Console EC2 → Security Groups → `sg-app`, abas Inbound (80; 22 /32) e Outbound (443, 80, 5432 → `sg-db`) | **sim**: é a evidência visual do networking e documenta a decisão do B6 | **Mascarar o IP pessoal da regra 22** (deixar "[IP oculto]/32") e a coluna **Owner/ID da conta**, se aparecer, **antes** de salvar no repositório |
| P2b | `e11b-sg-db-regras.png` | `sg-db`, aba Inbound: 5432 com origem `sg-app`; Outbound vazio | sim (barato; rubrica cat. 5) | Mascarar Owner/conta, se aparecer |
| P3 | `e11b-rds-conectividade.png` | RDS → `moodle-challenge-db` → "Conectividade e segurança": Acessível publicamente **Não**, subnet group, sub-redes em 2 AZs, SG `sg-db` | sim (fecha a L4) | Não capturar a aba "Configuração" com o ARN, ou então mascarar a conta. O endpoint pode aparecer |
| P4 | `e11b-actions-health-check.png` | Run do **Moodle Health Check** (`workflow_dispatch`, branch `feature/terraform-aws`, input = URL da EC2) verde, com o log do step mostrando HTTP 200 | **sim, o mais importante de hoje** (fecha a L1) | Roda a versão do `origin`, anterior ao 3becfe0: registrar isso no relatório. Guardar também a **URL do run** para o `entrega.md` |
| P5 | `e11b-terraform-apply.png` (opcional) | Fim do apply ("Apply complete! Resources: N added") e outputs, se o terminal ainda tiver a saída | útil, mas opcional | Os outputs não podem ter senha (são `sensitive`). Conferir antes de salvar |
| P6 | `e11b-docker-compose-ps.png` | `docker compose ps` com o compose final: `127.0.0.1:8080->80` e `moodle` `(healthy)`. O ideal é o mesmo print com o navegador em `localhost:8080` ao lado | sim (fecha a L3) | Não é AWS: pode ser feito depois do destroy. Manter o `e10-docker-compose-ps` como histórico |
| P7 (09/12) | `e12-pr-comentario-plan.png` | Comentário do plan na PR do fork ("Plan: 23 to add") e o check verde | **sim** (fecha a L2) | Linkar também a URL do comentário |

**Não vale a pena** fazer de novo: lista ou resumo da EC2, lista do RDS, home ou login do Moodle na AWS e a lista geral do Actions. Os e7/e8 já cobrem tudo isso.

## Mapa "campo do `entrega.md` → print" (para a E12)

Base dos links: `https://github.com/Sir-Jr/implement_Moodle/blob/<HASH-FINAL>/docs/img/evidencias/<arquivo>`. Usar o hash do commit final como permalink. **Os `e11-*` e `e11b-*` só existem depois do push.**

| Seção / campo do modelo | Print(s) a linkar | Observação |
|---|---|---|
| E1 — Screenshot do Moodle em localhost:8080 | `e10-moodle-local-dashboard-admin.png` + `e11b-docker-compose-ps.png` (ou `e10-docker-compose-ps.png`, se o P6 não for feito) | O enunciado pede "com o status dos containers", por isso os dois |
| E2 — Screenshot `terraform validate` | `e11-terraform-fmt-validate.png` | Cobre `fmt -check` e `validate` |
| E2 — Screenshot `terraform plan` sem erros | `e12-pr-comentario-plan.png` + URL do comentário (depois de 09/12); até lá, `e11-actions-terraform-plan.png` | Se usar o #26, explicar em "Observações" que o 18 é anterior ao B6 |
| E2 — Módulos networking/compute/database | (links de pasta, sem print) | Opcional em "Observações": `e11b-sg-app-regras.png`, `e11b-sg-db-regras.png`, `e11b-rds-conectividade.png`, `e11b-moodle-aws-dashboard.png` (ou `e7-moodle-aws-dashboard-admin.png`), `e7-ec2-resumo.png` |
| E3 — `docs/architecture-design.md` | (link do arquivo, sem print) | — |
| E4 — Screenshot ou link da execução no GitHub Actions | **URL do run** do Terraform Plan + `e8-actions-depois-da-correcao.png` + `e11-actions-plan-actions-por-sha.png` | O link do run é mais forte que o print. Acrescentar `e11b-actions-health-check.png` + URL do run, se o P4 for feito |
| E5 — Screenshot do Kiro Workflow | `e9-kiro-workflow-investigate-concluido.png` | Descrição a partir de `.agents/tasks/investigate-moodle-postgres.md`. O `e9-kiro-bugfix-concluido.png` pode ir em "Ferramentas de IA" |
| E6 — Screenshot `pytest -v` passando | `e10-pytest-v-parte2.png` (65 passed) + `e10-pytest-v-parte1.png` (comando e coleta) | Antes da E12, conferir se continuam 65 testes |
| E6 — Commits semânticos | (link `.../commits/feature/terraform-aws`, sem print) | — |

Não linkar no `entrega.md`: `e7-ec2-lista`, `e7-rds-lista`, `e7-moodle-aws-home`, `e7-moodle-aws-login`, `e8-actions-validate-corrigido`, `e8-actions-antes-da-correcao` (no máximo em "Observações", como transparência), `e9-kiro-recipe-investigate`, `e9-kiro-workflows-habilitado`, `e10-moodle-local-perfil-admin`, os 4 `e10-moodle-local-*` sem URL e `e11-actions-lista`.
