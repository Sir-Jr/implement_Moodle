# Relatório da sessão Claude — Prova P2 (parte prática)

> Registro de transparência: prompts **literais** da usuária, erros (meus, das ferramentas e do
> ambiente), decisões e pareceres. Nada aqui é resumido ou reescrito depois. Dados sensíveis
> (chaves, número de conta, senhas, IP pessoal) nunca entram neste arquivo.
>
> Ferramenta: Claude Code (Opus 5.5), sessão principal (autora/arquiteta) + agente revisor em segundo plano.
> Horários em BRT (UTC−3).

## Prompts da usuária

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

## Erros e ocorrências

| # | Data | Etapa | Tipo | O que aconteceu | Causa | Correção / situação |
|:-:|---|:-:|---|---|---|---|
| O01 | 02/12 | E0 | ambiente | `docker.exe ps` falhou: daemon do Docker Desktop não encontrado | Docker Desktop fechado no Windows | **resolvido** 02/12: Docker Desktop iniciado pelo terminal com autorização da usuária (P02) |
| O02 | 02/12 | E0 | ambiente | `aws sts get-caller-identity` → `ExpiredToken` | credenciais do Learner Lab vencidas | a usuária vai renovar (P02) |
| O03 | 02/12 | E0 | ambiente | `hypothesis` ausente: o `pytest` do template não roda | dependência não instalada | **resolvido** 02/12: instalado via `pip --target` (ver O07); 63 testes passam |
| O04 | 02/12 | E0 | ambiente | `graphviz` (`dot`) ausente | necessário para gerar o diagrama com ícones AWS | **resolvido** 02/12: a usuária instalou pelo terminal dela (opção A); `dot` 14.1.2 confirmado |
| O05 | 02/12 | E0 | pendência herdada | branch local `feature/terraform-aws` com 11 arquivos alterados e sem commit (preparação de 18/11) | trabalho anterior não validado | revisar na E0, junto com a E3–E5 |
| O06 | 02/12 | E0 | ferramenta | `checar.sh` acusou 12 ✖ no fork: valores de exemplo nos docs do template, link quebrado em `docs/architecture.md`, commits do upstream fora do padrão e cache do provider quebrado | conteúdo herdado do template, não dos arquivos novos | **resolvido** 02/12: `.checar-permitidos` (6 regex, cada exemplo conferido), link corrigido, `terraform init` refeito; o aviso dos commits do upstream some quando a branch tiver commits próprios (o `checar.sh` passa a olhar só `main..HEAD`) |
| O07 | 02/12 | E0 | ambiente | `pip install --user` recusado (PEP 668, Python do sistema "externally managed"); `python3 -m venv` criou o ambiente sem `pip` (falta `ensurepip`) | Python 3.14 da distribuição, sem `python3-venv` | usei `pip --target ~/.local/share/moodle-p2-pylib` + `PYTHONPATH`, sem `--break-system-packages`; venv incompleto apagado |
| O08 | 02/12 | E0 | ambiente | `sudo` exige senha: não consigo instalar o `graphviz` pelo `apt` | permissão de administrador | **resolvido** 02/12 pela usuária (opção A) |
| O09 | 02/12 | E0 | ambiente | `! sudo apt install -y graphviz` falhou: "sudo: A terminal is required to authenticate" | o prefixo `!` roda sem TTY, então o `sudo` não consegue pedir a senha (minha instrução na resposta à P02 estava errada para este caso) | **resolvido** 02/12: a usuária escolheu a opção A (terminal próprio) |
| O10 | 02/12 | E0 | ferramenta | o hook `pre-commit` bloquearia o primeiro commit: com `main` = HEAD, o `checar.sh` confere os últimos 20 commits, incluindo os 6 do upstream fora do padrão | base de comparação errada para um fork | **resolvido** 02/12: hook passa `--base upstream/main`; resultado "tudo certo", exit 0 |

## Decisões

| # | Data | Decisão | Quem decidiu | Motivo |
|:-:|---|---|---|---|
| D01 | 02/12 | Onde prova e template divergem, vale a prova (tabela na seção 6 do plano) | usuária (P04, aprovação do plano) | o enunciado da prova é o critério de correção |
| D02 | 02/12 | Spec do Kiro para o módulo `networking` | usuária (P03) | módulo com mais recursos e regras de segurança; o enunciado pede o mais complexo |
| D03 | 02/12 | Relatórios e pareceres commitados no fork em `docs/processo/` | usuária (P03) | transparência do processo |
| D04 | 02/12 | Plano aprovado, incluindo as recomendações R1–R15 da seção 5 (R4 e R11 testados na E4; R8 opcional na E8; R15 não adotada) | usuária (P04) | — |
| D05 | 02/12 | **Nenhum PR antes de 09/12/2026**, e a partir dessa data só com permissão explícita; pedido anterior será recusado | usuária (P05) | proteger a entrega única da prova |

## Pareceres da revisora

| Parecer | Etapa | Veredito | Decisão da usuária |
|---|:-:|---|---|
| — | — | — | — |
