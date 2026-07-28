---
id: 0001
title: Evoluir a API pública por extensões opcionais e hooks de customização
status: accepted
date: 2026-07-26
tags: [architecture, ui, cross-cutting]
---

# 0001 - Evoluir a API pública por extensões opcionais e hooks de customização

## Context

O pacote precisa ampliar regras de validação e possibilidades de apresentação sem interromper consumidores existentes.
A versão 2.0 adicionou variações de regra, ordenação, estilos, ícones, mensagens e layout sobre uma API já publicada.
Concentrar cada variação em uma API incompatível ou em widgets separados elevaria o custo de migração e fragmentaria o uso do componente.

## Decision

A API pública evolui por parâmetros opcionais com defaults compatíveis e hooks progressivos de customização. O widget oferece comportamento pronto para uso e permite substituir partes específicas, como ícones, itens, ordenação e expressões regulares.

## Consequences

**Pros:**
- Preserva integrações existentes durante a evolução do pacote.
- Permite customização incremental sem exigir fork do componente.
- Mantém um único ponto de entrada para o checklist.

**Cons:**
- Aumenta a superfície e a complexidade do construtor público.
- Exige testes de regressão para defaults e combinações de opções.

**Neutros:**
- Novas extensões precisam manter defaults coerentes com versões anteriores.

## Alternatives considered

- **Introduzir widgets especializados ou uma API 2.x incompatível e menor** — rejeitada porque fragmentaria a integração e obrigaria consumidores existentes a migrar.

## Applied in
