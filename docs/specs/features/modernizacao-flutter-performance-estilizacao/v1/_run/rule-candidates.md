# Rule candidates — modernizacao-flutter-performance-estilizacao/v1

> Append-only. Cada tópico abaixo é um candidato a regra detectado durante um run.
> Consumido por `/agent-spec-mine-rule-candidates` e `/agent-spec-curate-project-rules`.

## [pre_refinement_decision] Modernização do package

**Regra que isto sugere:** manter o package alinhado à versão estável atual do Flutter.

**O que ela faria (simples):** evita que a compatibilidade declarada se distancie indefinidamente da matriz realmente validada.

- Evidência: "Modernizar o package `password_check` para a versão estável atual do Flutter." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [repeated_assertion_shape] Sequência de eventos de validação

**Regra que isto sugere:** padronizar a verificação incremental da sequência de eventos de validação em um helper comportamental compartilhado.

**O que ela faria (simples):** mantém explícita a sequência esperada e reduz repetição nos testes de lifecycle sem esconder o contrato.

- Evidência: `expect(events, [...])` repetido em cinco etapas do CT-004 e em outros cenários de callback — `test/password_checklist_test.dart:369`
- Sinal: `repeated_assertion_shape` · Origem: `agent-spec-qa-validator` · 2026-07-27

---

## [pre_refinement_decision] Performance do PasswordChecklist

**Regra que isto sugere:** melhorias do `PasswordChecklist` devem preservar resposta visual imediata.

**O que ela faria (simples):** impede que otimizações reduzam o feedback visual percebido pelo consumidor.

- Evidência: "Melhorar a performance do `PasswordChecklist`." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [pre_refinement_decision] Compatibilidade da API 2.x

**Regra que isto sugere:** evoluções de estilização preservam a API pública da linha 2.x.

**O que ela faria (simples):** evita migrações obrigatórias em mudanças visuais ou comportamentais compatíveis.

- Evidência: "Evoluir a estilização sem quebrar a API 2.x." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [pre_refinement_decision] Baseline Flutter 3.41

**Regra que isto sugere:** o package suporta Flutter 3.41 ou superior.

**O que ela faria (simples):** transforma a janela de compatibilidade em limite explícito e verificável.

- Evidência: "Suportar Flutter 3.41 ou superior." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [pre_refinement_decision] Callback por transição global

**Regra que isto sugere:** atualizar a UI imediatamente e notificar o consumidor apenas quando a validade global mudar.

**O que ela faria (simples):** preserva feedback por regra sem emitir callbacks globais redundantes.

- Evidência: "Preservar atualização visual imediata e notificar o consumidor somente quando a validade global mudar." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [pre_refinement_decision] Defaults e customizações visuais

**Regra que isto sugere:** defaults visuais evoluem sem invalidar customizações explícitas.

**O que ela faria (simples):** protege consumidores que usam cores, estilos, ícones e builders próprios.

- Evidência: "Usar defaults sensíveis ao tema, preservando customizações explícitas." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27

---

## [pre_refinement_decision] Qualidade mensurável

**Regra que isto sugere:** modernizações do package exigem evidências reproduzíveis de compatibilidade e regressão.

**O que ela faria (simples):** converte benefícios declarados em critérios verificáveis na CI e nos testes.

- Evidência: "Adotar um contrato de qualidade mensurável." — `pre-refinement.md §11`
- Sinal: `pre_refinement_decision` · Origem: `agent-spec-sdd-run-tasks` · 2026-07-27
