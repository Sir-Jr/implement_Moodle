# Plano da Prova P2 (parte prática): orquestração Claude + Kiro

> Documento de processo. Fonte da verdade do enunciado: `provas/prova-segundo-bimestre-pratica.md`
> (repositório da disciplina). Onde o template (`CHALLENGE.md`, `docs/evaluation-rubric.md`) divergir
> do enunciado da prova, **vale o enunciado da prova** (ver seção 6).
>
> Criado em 02/12/2026. Estado: **aprovado por Sirlande em 02/12/2026** (D04). Spec do Kiro: módulo `networking` (D02).

## 1. Papéis

| Papel | Quem | Faz | Não faz |
|---|---|---|---|
| Arquiteto e autor | Claude (sessão principal) | escreve código, `architecture-design.md`, scripts de validação, prompts do Kiro; roda testes de desenvolvimento; avalia e aprova cada etapa | não commita sem OK de Sirlande; não roda `terraform apply` sem parecer da revisora |
| Revisor | Agente revisor (Claude, em segundo plano, só leitura) | emite parecer `Vnn.md` via `pareceres.sh` em cada etapa | não edita o repositório, não commita, não roda terraform/docker |
| Executor (previsto; ver D12) | Kiro | gera a Spec, executa o Kiro Workflow, roda as execuções oficiais (Docker, pytest, plan) que viram evidência | não escreve código fora de `.kiro/specs/`; não reformula a arquitetura |
| Decisão | Sirlande | aprova cada etapa, faz as ações que só Sirlande pode fazer (Learner Lab, secrets, screenshots, Pricing Calculator) | — |

O princípio de economia é: **o Claude pensa e escreve, o Kiro executa e evidencia**. Toda tarefa que o
Claude consegue fazer sem perder evidência obrigatória fica com o Claude.

## 2. Requisitos Kiro (Entregável 5, 15%) — análise

| Item do enunciado | Peso | O que exige de fato | Onde o Kiro é insubstituível | Como gastar menos crédito |
|---|:-:|---|---|---|
| Kiro Spec | 8% | Requirements + Design + Tasks de **um** módulo Terraform, em `.kiro/specs/<modulo>/`, com ≥1 tarefa concluída | a Spec precisa ser gerada pelo fluxo Spec do Kiro (evidência de uso real) | um único prompt que aponta para `docs/architecture-design.md` como fonte; o Kiro não precisa inventar nada, só estruturar. Aprovar cada fase sem pedir reescrita, salvo erro real |
| Kiro Workflow | 7% | ≥1 workflow (ex.: `feature-pipeline` ou `investigate`) + screenshot + 2–5 linhas no `entrega.md` | o screenshot da interface do Kiro | rodar o workflow sobre um módulo **já pronto e testado** (revisão), não para gerar do zero |
| Transparência | — | relatar o que o Kiro gerou, o que foi ajustado e por quê | — | o Claude registra os ajustes; o Kiro não precisa escrever relatório |

**Ponto de atenção:** os nomes `feature-pipeline` e `investigate` vêm do enunciado. Antes da etapa do
Workflow, Sirlande confere na interface do Kiro quais workflows existem na versão instalada (sem gastar
crédito: só abrir o menu). Se os nomes forem outros, registramos a diferença no relatório.

### Regras para os prompts do Kiro (economia de crédito)

| # | Regra | Por quê |
|:-:|---|---|
| 1 | Um prompt = uma tarefa, com o arquivo de entrada e a saída esperada | evita idas e vindas |
| 2 | Apontar para arquivos (`docs/architecture-design.md`) em vez de colar texto | o contexto vem do repositório, não do prompt |
| 3 | Execuções viram **um** comando: `scripts/validar.sh <alvo>` (escrito pelo Claude) | o Kiro roda uma linha e devolve o resumo, em vez de várias rodadas de terminal |
| 4 | Pedir saída curta: "responda só com o resultado e o exit code" | resposta longa também gasta crédito |
| 5 | Steering mínimo (≤ 20 linhas) em `.kiro/steering/` | é enviado em toda chamada; grande demais custa caro |
| 6 | O Kiro só recebe a tarefa depois que o Claude testou e a revisora aprovou | erro descoberto no Kiro custa crédito; no Claude, não |
| 7 | Todos os prompts do Kiro são escritos antes, em `relatorio-kiro.md`, e colados literalmente | o registro literal fica pronto sem trabalho extra |

## 3. Divisão de trabalho por entregável

| # | Entregável (peso) | Claude | Kiro | Sirlande |
|:-:|---|---|---|---|
| 1 | Docker local (15%) | confere `.env`/`.gitignore`, testa a subida em desenvolvimento | execução oficial `scripts/validar.sh docker` | screenshot de localhost:8080 + `docker compose ps` |
| 2 | Terraform (30%) | escreve `networking`, `database`, `compute`, `user_data.sh`; `fmt`/`validate` | execução oficial `scripts/validar.sh terraform` (fmt, validate, plan) | credenciais do Learner Lab; screenshots |
| 3 | Arquitetura (15%, **eliminatório**) | escreve `docs/architecture-design.md` + diagrama com ícones AWS | lê como fonte da Spec | link da AWS Pricing Calculator |
| 4 | `terraform-plan.yml` (15%) | escreve o workflow | — | cadastra os 3 secrets; abre PR no fork; screenshot do Actions |
| 5 | Kiro (15%) | prepara os prompts; registra ajustes | **Spec** + **Workflow** | screenshots da interface do Kiro |
| 6 | Organização (10%) | README, `.gitignore`, commits semânticos, `pytest` em dev | execução oficial `scripts/validar.sh pytest` | screenshot do pytest |

## 4. Etapas (cada uma: produzir → testar → parecer da revisora → aprovação → commit)

| Etapa | Entrega | Executor | Critério de pronto | Parecer |
|:-:|---|---|---|:-:|
| E0 | Preparação: hook `checar.sh`, dependências do pytest, `graphviz`, relatórios, decisões da seção 6 | Claude + Sirlande | `checar.sh` sem ✖; `pytest` roda | — |
| E1 | `docs/architecture-design.md` v1 (contrato do projeto) + diagrama | Claude | nenhum `<!-- TODO` restante; seções do template intactas | **V01** |
| E2 | Kiro Spec do módulo escolhido, a partir da arquitetura aprovada | Kiro | 3 arquivos em `.kiro/specs/<modulo>/`, coerentes com a arquitetura | **V02** |
| E3 | Módulo `networking` | Claude | `fmt`, `validate`, `pytest` ok | — |
| E4 | Módulo `database` | Claude | idem | — |
| E5 | Módulo `compute` + `user_data.sh` + raiz | Claude | idem + `bash -n user_data.sh` | — |
| E6 | `terraform plan` local (Learner Lab) | Kiro (oficial) | plan sem erros; revisão do plan antes de qualquer apply | **V03** |
| E7 | (opcional) `apply` → health-check → `destroy` | Sirlande/Kiro | Moodle responde no DNS público; recursos destruídos | — |
| E8 | `terraform-plan.yml` + PR no fork | Claude + Sirlande | job verde no PR com o comentário do plan | — |
| E9 | Kiro Workflow sobre um módulo pronto | Kiro | screenshot + descrição de 2–5 linhas | — |
| E10 | Docker local oficial + README + pytest oficial | Kiro + Claude | screenshots; README com as 4 seções pedidas | — |
| E11 | Revisão final (checklist do enunciado item a item) | revisora | todos os itens com evidência | **V04** |
| E12 | `entrega.md` + PR na disciplina (`prova2/6325269`) | Claude + Sirlande | PR `[Prova P2] RA: 6325269 - Sirlande Martins` com só o `entrega.md` | — |

A ordem coloca a arquitetura antes do código de propósito: o `architecture-design.md` é o contrato que
o Claude implementa, que o Kiro usa como fonte da Spec e que a revisora usa para conferir o resto.

## 5. Além do enunciado (recomendações)

| Área | Prática | Custo/risco | Recomendação |
|---|---|---|---|
| Segurança | IMDSv2 obrigatório (`http_tokens = "required"`) na EC2 | nenhum | **adotar** |
| Segurança | EBS e RDS criptografados (`encrypted`, `storage_encrypted`) | nenhum no Lab | **adotar** |
| Segurança | SSH desligado por padrão (`ssh_allowed_cidr` vazio = sem regra 22); acesso por Session Manager | o enunciado pede SSH restrito ao IP: manter a regra quando a variável tiver valor | **adotar** (regra condicional) |
| Segurança | `rds.force_ssl` via parameter group | o Moodle precisa conectar com SSL; testar | avaliar na E4 |
| Segurança | senha do banco via `TF_VAR_db_password` / secret do GitHub, `sensitive = true` | nenhum | **adotar** (exigido) |
| Segurança | `user_data` sem senha em texto plano no log do cloud-init | moderado | **adotar** (arquivo `.env` com `chmod 600`, sem `set -x`) |
| Segurança | saída do `sg-app` restrita a 443/80 e 5432 só para o `sg-db` (Trivy AWS-0104) | contraria o enunciado ("permite saída irrestrita") | **não adotar** (D17, 08/12): testada no Lab e guardada como evolução em `docs/processo/evolucoes/` |
| CI/CD | `permissions:` mínimas no workflow, `concurrency`, actions fixadas por versão | nenhum | **adotar** |
| CI/CD | varredura estática (`tfsec`/`checkov`) e de segredos (`gitleaks`) no CI | +1 job | sugerir como extra na E8 |
| Governança | `default_tags` (Project, Owner, Environment, DataClassification, ManagedBy) | nenhum | **adotar** |
| Governança de dados | seção LGPD no `architecture-design.md`: o Moodle guarda dados pessoais de alunos (classificação, retenção, backup, acesso) | só texto | **adotar** |
| Governança | `backup_retention_period` ≥ 1 e janela de manutenção no RDS | o Lab pode limitar | avaliar na E4 |
| Eng. de software | `variables.tf` com `validation` (CIDR, tipo de instância permitido) | nenhum | **adotar** |
| Eng. de software | ADRs curtos dentro da seção "Decisões de Design" | só texto | **adotar** |
| Integridade | relatórios de prompts e erros (Claude e Kiro), pareceres numerados, commits sem reescrita de histórico | nenhum | **adotar** (pedido de Sirlande) |
| Estado | backend S3 + DynamoDB | o SCP do Lab bloqueia `GetBucketObjectLockConfiguration` (visto na Aula 05) e o enunciado não pede | **não adotar**; citar como evolução |

## 6. Divergências entre a prova e o template (decisão: vale a prova)

| Tema | Template / rubrica | Prova P2 | Aplicado |
|---|---|---|---|
| Tipo da EC2 | `t3.medium` | `t3.micro` | `t3.micro` (justificar no doc) |
| Perfil IAM | `LabRole` via data source | `iam_instance_profile = "LabInstanceProfile"` | `LabInstanceProfile` |
| Subnets públicas | 1 | ≥ 2 em AZs diferentes | 2 |
| Gatilho do plan | `workflow_dispatch` | a cada Pull Request, com comentário na PR | `pull_request` **e** `workflow_dispatch` (cobre os dois) |
| Outputs | raiz: `ec2_public_dns`, `rds_endpoint`, `vpc_id` | compute: `public_ip`, `public_dns`; database: host, porta, nome, usuário, senha | os dois conjuntos |
| Secrets | 2 (`ACCESS_KEY`, `SECRET`) | 3 (inclui `AWS_SESSION_TOKEN`) | 3 |

## 7. Registro e transparência

| Arquivo | Conteúdo | Quem atualiza |
|---|---|---|
| `docs/processo/relatorio-claude.md` | prompts literais de Sirlande nesta sessão, erros, decisões | Claude, a cada etapa |
| `docs/processo/relatorio-kiro.md` | prompts do Kiro (escritos antes, colados literalmente), erros e ajustes | Claude escreve; Sirlande confirma o que o Kiro respondeu |
| `../pareceres-implement_Moodle/Vnn.md` | pareceres da revisora | revisora → Claude → Sirlande; copiados para `docs/processo/pareceres/` no fim |

Regra: todo erro entra no relatório **na hora**, inclusive os meus, com causa e correção. Nenhum dado
sensível (chaves, conta AWS, senhas, IP pessoal) entra em nenhum desses arquivos.

## 8. Como o plano foi executado (atualização de 02/12/2026, D12)

O Kiro fez o que a prova exige dele: a Spec do `networking` (K01), a tarefa 2 da Spec (K02c), um agente Bug Fix (K04) e
o **Kiro Workflow `investigate`** (K05). A "execução oficial única" pelo Kiro (K03) **não foi feita**: o Docker local, o
pytest e os `terraform fmt/validate/plan` foram executados no terminal de Sirlande (prints em `docs/img/evidencias/`) e
no GitHub Actions. Motivo: a Spec custou 9,33 créditos, muito acima do previsto, e a prova não exige que essas execuções
passem pelo Kiro. Gasto final do Kiro: 11,95 de 50 créditos.
