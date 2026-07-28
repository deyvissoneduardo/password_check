# Integração agent-spec com Codex

Este repositório contém workflows reutilizáveis em `.codex/skills`, agentes
especializados em `.codex/agents` e orientações de workflow em `.codex/rules`.

## Skills

- Use as skills disponibilizadas em `.agents/skills` (link para
  `.codex/skills`) quando o pedido corresponder ao `name`/`description` do
  respectivo `SKILL.md`.
- Ao selecionar uma skill, leia o `SKILL.md` completo e siga também os
  arquivos de `references/`, `assets/` e `scripts/` que ele declarar como
  obrigatórios.

## Agentes especializados

- Quando uma skill pedir delegação para um agente `agent-spec-*`, use o custom
  agent de mesmo nome definido nos arquivos TOML em `.codex/agents/`.
- Cada custom agent TOML aponta para sua especificação detalhada em Markdown.
  O agente delegado deve ler essa especificação por completo antes de agir.
- Respeite os contratos de saída dos agentes, especialmente respostas
  exclusivamente em JSON quando exigidas.

## Regras dos workflows

Os Markdown em `.codex/rules/` são instruções de domínio do framework
agent-spec; não são regras de permissão de comandos do Codex.

Antes de executar qualquer skill `agent-spec-*`, leia:

1. `.codex/rules/agent-spec-shared.md`;
2. `.codex/rules/agent-spec-workflow-rules.md`;
3. as regras específicas abaixo que correspondam ao workflow:
   - SDD: `.codex/rules/agent-spec-sdd-workflow-rules.md`;
   - miniSpec: `.codex/rules/agent-spec-minispec-workflow-rules.md`;
   - TaskCard: `.codex/rules/agent-spec-taskcard-workflow-rules.md`;
   - ADR: `.codex/rules/agent-spec-adr-workflow-rules.md`.

Quando uma skill atravessar mais de um workflow, carregue todas as regras
específicas aplicáveis. Regras mais específicas prevalecem sobre as
compartilhadas em caso de conflito.

