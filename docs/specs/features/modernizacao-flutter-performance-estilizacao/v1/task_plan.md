# TASK PLAN – Plano de Execução das Tasks

## 1. Identificação

- **Feature/Projeto**: password_check
- **Responsável (Tech Lead)**: DeyvissonEduardo
- **Data**: 2026-07-26
- **Status**: Concluído
- **TECH_SPEC**: `docs/specs/features/modernizacao-flutter-performance-estilizacao/v1/tech_spec.md`
- **PRD**: `docs/prds/features/modernizacao-flutter-performance-estilizacao/v1/prd.md`

---

## 2. Objetivo do Task Plan

Modernizar o package para Flutter 3.41+, reduzir callbacks redundantes e consolidar customização e acessibilidade, preservando integralmente a API pública e os defaults visuais da linha 2.x.

---

## 3. Macro-Fases

- **Fase 1 — Compatibilidade e contrato público**
  - Objetivo: estabelecer baseline e evidência reproduzível da janela suportada.
  - Tasks: T1
- **Fase 2 — Performance comportamental**
  - Objetivo: preservar feedback e emissão inicial, eliminando notificações posteriores redundantes.
  - Tasks: T2
- **Fase 3 — Compatibilidade visual e validação**
  - Objetivo: preservar defaults/hooks, melhorar semântica e consolidar evidências de release.
  - Tasks: T3

---

## 4. Lista de Tasks

| ID | Nome da Task | Arquivo | Fase | Dependências | Pode Rodar em Paralelo? | Status |
|---|---|---|---|---|---|---|
| T1 | Estabelecer baseline Flutter e matriz de compatibilidade | [T1](tasks/T1.md) | 1 | — | Não | Concluído |
| T2 | Otimizar validação e sincronizar lifecycle do widget | [T2](tasks/T2.md) | 2 | T1 | Não | Concluído |
| T3 | Preservar customização visual e consolidar acessibilidade | [T3](tasks/T3.md) | 3 | T2 | Não | Concluído |

### 4.1 Ordem de Execução

```text
T1 → T2 → T3
```

O paralelismo é `Não`: T2 depende da baseline validada por T1; T2 e T3 modificam o mesmo widget e a mesma suíte, e T3 documenta o comportamento final produzido por T2.

---

## 5. Rastreabilidade: User Stories → Tasks

| User Story | Definição Técnica | Tasks | Status |
|---|---|---|---|
| US-01 | Flutter 3.41.0/3.44.7, Dart 3.11 e CI multiplataforma | T1 | Concluído |
| US-02 | Baseline inicial e deduplicação por transição global | T2 | Concluído |
| US-03 | Defaults/hooks 2.x, escala de texto e `MergeSemantics` | T3 | Concluído |
| US-04 | Matriz, regressões públicas, documentação e release 2.1.0 | T1, T2, T3 | Concluído |

---

## 6. Dependências Gerais

- T1 deve validar as versões fixas antes da implementação comportamental.
- T2 estabelece o comportamento final que T3 documentará e complementará visualmente.
- Não há API remota, banco, hardware, design relacionado ou dependência externa nova.
- ADR-0001 governa T2 e T3.

---

## 7. Critérios de Conclusão da Feature

- [x] T1, T2 e T3 concluídas e aprovadas nos gates declarados.
- [x] Flutter 3.41.0 e 3.44.7 configurados na matriz reproduzível.
- [x] Analyze, tests e builds Web/Android/iOS configurados; validação local aplicável concluída.
- [x] CT-001 a CT-008 aprovados, sem duplicação entre tasks.
- [x] CA-01 a CA-11 e US-01 a US-04 cobertos.
- [x] Callback inicial preservado e repetições posteriores deduplicadas.
- [x] Defaults, hooks, escala de texto e semântica preservados/validados.
- [x] README, CHANGELOG e example coerentes com a versão 2.1.0.

---

## 8. Riscos & Mitigações

- Deduplicação quebrar consumidores do callback inicial → baseline inicial explícita e CT-003/004.
- Lifecycle manter listener/estado obsoleto → `didUpdateWidget` e CT-002.
- Alteração visual acidental → ADR-0001 e CT-005/006.
- Regressão acessível → CT-007/008 sem golden frágil.
- Matriz superior ficar obsoleta → eixo 3.44.7 fixo e atualização somente revisada.

---

## 9. Checklist Final

- [x] Task Plan completo
- [x] Tasks mapeadas
- [x] Dependências validadas
- [x] Rastreabilidade User Stories → Tasks preenchida
- [x] Paralelismo derivado do grafo, símbolos e arquivos compartilhados
