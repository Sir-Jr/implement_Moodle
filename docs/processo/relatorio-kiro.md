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
| K01 | E2 | Spec | Spec do módulo escolhido a partir da arquitetura | a escrever depois da V01 |
| K02 | E6 | Vibe | `scripts/validar.sh terraform` (fmt, validate, plan) | a escrever na E6 |
| K03 | E9 | Workflow | revisão do módulo pronto com o workflow disponível | a escrever na E9 |
| K04 | E10 | Vibe | `scripts/validar.sh docker` e `scripts/validar.sh pytest` | a escrever na E10 |

## Execuções

| ID | Data | Resultado | Erros | Ajustes manuais e por quê |
|---|---|---|---|---|
| — | — | — | — | — |
