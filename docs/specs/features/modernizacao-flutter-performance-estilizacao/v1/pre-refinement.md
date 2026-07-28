# Pré-Refinamento — Brainstorm de Produto

> Artefato **intermediário** (anterior ao PRD / INTENT / TaskCard), produto de um brainstorm em **Tree of Thought**: divergir os rumos possíveis, podar com o usuário e convergir.
>
> **Legenda:**
> - Linhas sem marcação = **FATO** (afirmado pelo usuário).
> - `[HIPÓTESE]` = inferência da skill que precisa ser validada.
> - `[DÚVIDA]` = ponto em aberto, detalhado na seção 13.
> - `[fora do escopo do projeto]` = rumo que extrapola o que este projeto se propõe a ser.

---

## 1. Metadados

- **Nome da Ideia / Feature**: Modernização Flutter, performance e estilização
- **Fonte da ideia**: texto livre
- **Autor**: usuário
- **Data**: 2026-07-26
- **Versão**: v1
- **Status**: Pronto para próxima etapa
- **Relacionados**: ADR-0001 — Evoluir a API pública por extensões opcionais e hooks de customização

---

## 2. Ideia Resumida (uma frase)

Modernizar o package `password_check` para Flutter 3.41 ou superior, melhorar a resposta do `PasswordChecklist` e integrar seus defaults visuais ao tema do aplicativo sem quebrar a API 2.x.

---

## 3. Esqueleto do Tema (Fase 1 — ramos da árvore)

| # | Ramo | Status (Fase 1) |
|---|------|-----------------|
| A | Compatibilidade e adoção | explorar |
| B | Performance percebida | explorar |
| C | Estilo integrado ao aplicativo | explorar |
| D | Confiança na evolução | explorar |

---

## 4. Árvore de Rumos (Fase 2 — Tree of Thought)

### Ramo A — Compatibilidade e adoção

**Direções candidatas:**

- **A1 — Somente a geração estável atual**: restringir o package à série estável vigente.
  - _Exemplo:_ consumidores precisariam atualizar o Flutter antes de adotar a nova versão.
  - _Viabilidade:_ simplifica a manutenção, mas reduz o público compatível.
- **A2 — Janela moderna de compatibilidade**: adotar Flutter 3.41 como baseline e validar também na série 3.44 stable.
  - _Exemplo:_ projetos na geração estável anterior continuam atendidos enquanto o package acompanha a atual.
  - _Viabilidade:_ substitui suporte histórico ilimitado por uma janela verificável.
- **A3 — Manter o mínimo legado**: preservar a declaração de Flutter 1.17 e modernizar apenas o ambiente de desenvolvimento.
  - _Exemplo:_ o package continuaria prometendo suporte a versões que não integram sua validação regular.
  - _Viabilidade:_ amplia o alcance nominal, mas torna a promessa difícil de comprovar.

**Direção escolhida**: A2 — equilíbrio entre modernização, alcance e suporte verificável.
**Podadas / adiadas**: A1 (alcance restrito demais), A3 (promessa de compatibilidade não comprovada).

### Ramo B — Performance percebida

**Direções candidatas:**

- **B1 — Otimização invisível**: reduzir trabalho preservando todas as notificações atuais.
  - _Exemplo:_ cada caractere digitado continuaria notificando o mesmo resultado global.
  - _Viabilidade:_ baixo risco, mas ganho percebido limitado.
- **B2 — Contrato orientado a mudanças reais**: manter resposta visual imediata e notificar o consumidor somente quando a validade global mudar.
  - _Exemplo:_ mudanças entre dois estados ainda inválidos atualizam as regras visuais sem repetir `false` ao consumidor.
  - _Viabilidade:_ corresponde ao comportamento descrito na documentação pública e pode ser medido.
- **B3 — Modos configuráveis de atualização**: expor opções de frequência de notificação.
  - _Exemplo:_ cada consumidor escolheria entre notificação contínua ou apenas por mudança.
  - _Viabilidade:_ flexível, mas aumenta a API e o custo cognitivo.

**Direção escolhida**: B2 — elimina notificações redundantes sem perder feedback visual imediato.
**Podadas / adiadas**: B1 (benefício limitado), B3 (complexidade pública sem demanda comprovada).

### Ramo C — Estilo integrado ao aplicativo

**Direções candidatas:**

- **C1 — Defaults sensíveis ao tema**: acompanhar cores, tipografia e acessibilidade do aplicativo, preservando overrides.
  - _Exemplo:_ sem configuração explícita, o checklist acompanha os temas claro e escuro do app.
  - _Viabilidade:_ reutiliza as customizações e builders já expostos pela API 2.x.
- **C2 — Variantes visuais prontas**: oferecer apresentações compacta, confortável e discreta.
  - _Exemplo:_ formulários densos escolheriam uma variante compacta.
  - _Viabilidade:_ conveniente, mas amplia a superfície pública e a manutenção visual.
- **C3 — Renovação visual opinativa**: impor nova aparência e motion como default.
  - _Exemplo:_ regras concluídas receberiam transições e destaque próprios.
  - _Viabilidade:_ maior impacto visual, porém altera inesperadamente aplicativos existentes.

**Direção escolhida**: C1 — moderniza os defaults sem impor identidade visual nem invalidar customizações.
**Podadas / adiadas**: C2 (adiada até existir demanda), C3 (risco de quebra visual).

### Ramo D — Confiança na evolução

**Direções candidatas:**

- **D1 — Regressão funcional essencial**: validar apenas regras e customizações existentes.
  - _Exemplo:_ cobrir defaults, builders e ordenação.
  - _Viabilidade:_ esforço menor, mas não comprova performance nem qualidade visual.
- **D2 — Contrato de qualidade mensurável**: combinar regressão, matriz de SDKs, notificações, acessibilidade e migração.
  - _Exemplo:_ comprovar ausência de estados globais repetidos e legibilidade em temas claro e escuro.
  - _Viabilidade:_ aumenta a confiança para publicar a modernização.
- **D3 — Pré-lançamento prolongado**: depender de um ciclo público de preview.
  - _Exemplo:_ publicar uma versão prerelease antes da estável.
  - _Viabilidade:_ útil para bases amplas, mas não há evidência atual dessa necessidade.

**Direção escolhida**: D2 — torna os benefícios auditáveis e reduz regressões silenciosas.
**Podadas / adiadas**: D1 (cobertura insuficiente), D3 (sem evidência de necessidade).

---

## 5. Problema

- **Qual é a dor real hoje?** O package declara suporte desde Flutter 1.17, usa tooling antigo e seus defaults visuais não expressam integração explícita com temas modernos.
- **Como o problema aparece no dia a dia?** Consumidores recebem notificações globais repetidas durante a digitação e precisam customizar o widget para harmonizá-lo com o tema do aplicativo.
- **Quem sente o impacto?** Desenvolvedores que mantêm o package e equipes que o integram em aplicativos Flutter.
- **Por que resolver agora?** A distância entre a configuração declarada e a geração atual do Flutter aumenta o custo e a incerteza de manutenção.

---

## 6. Objetivo Principal

- **Qual é o resultado esperado ao final?** Uma nova evolução do package com suporte verificável a Flutter 3.41+, feedback visual imediato, menos notificações redundantes e defaults integrados ao tema.
- **Qual mudança de comportamento/estado deve acontecer?** Consumidores adotam a versão moderna sem alterar integrações válidas da API 2.x e recebem um componente mais coerente visualmente.

---

## 7. Público / Usuário Envolvido

- **Persona primária**: desenvolvedor Flutter que integra o package em formulários.
- **Persona secundária**: mantenedor do `password_check`.
- **Contexto de uso**: aplicativos Flutter com formulários de senha, temas próprios e necessidade de validação em tempo real.

---

## 8. Escopo Inicial (resultado da convergência)

- [ ] Estabelecer e documentar suporte a Flutter 3.41 ou superior, validando a série estável atual.
- [ ] Preservar atualização visual imediata e evitar notificações globais redundantes.
- [ ] Fazer os defaults visuais acompanharem o tema do aplicativo sem remover overrides ou builders.
- [ ] Definir evidências de regressão, compatibilidade, acessibilidade, performance percebida e migração.
- [ ] Preservar a API pública 2.x conforme a ADR-0001.

---

## 9. Fora do Escopo (podado / adiado)

- Suporte declarado desde Flutter 1.17 — promessa ampla sem validação contínua.
- Exigir exclusivamente a série Flutter 3.44 — reduziria desnecessariamente o alcance.
- Modos públicos configuráveis de frequência de callback — complexidade sem demanda comprovada.
- Variantes visuais prontas — adiadas até existir evidência de uso.
- Renovação visual opinativa — risco de quebra visual para consumidores.
- Ciclo prolongado de prerelease — sem evidência de base consumidora que o justifique.
- Novas regras de senha ou mudança das regras existentes — não faz parte desta modernização.

---

## 10. Ancoramento no Projeto (guarda de escopo)

- **O que o projeto É**: o `README.md` define um package Flutter de checklist de senha em tempo real, customizável em regras, cores, mensagens, ícones e layout.
- **PRDs / specs existentes consultados**:
  - Nenhum PRD ou spec anterior encontrado.
- **Capacidades reutilizáveis**:
  - **Persistência**: N/A — o package não persiste dados.
  - **Autenticação / autorização**: N/A — o package valida e apresenta critérios, sem autenticar usuários.
  - **Outros módulos internos**: `PasswordChecklist`, `PasswordRuleType`, `PasswordRuleItem`, mensagens padrão, `itemBuilder`, `customIconBuilder`, ordenação e regex configurável.
- **ADRs consultadas**:
  - ADR-0001 — evolução da API por extensões opcionais e hooks de customização.
- **Conflitos / sobreposições detectados**: nenhuma spec concorrente; qualquer mudança visual ou de callback precisa preservar a API 2.x.

---

## 11. Premissas e Decisões já tomadas

**Premissas:**

- [HIPÓTESE] Projetos em Flutter 3.41 ainda representam consumidores relevantes; justificativa: foi escolhida uma janela que inclui a geração anterior à atual.
- [HIPÓTESE] Notificações globais redundantes não são usadas deliberadamente por consumidores; justificativa: a documentação descreve o callback como acionado quando a validação muda.
- [HIPÓTESE] Integração automática com o tema agrega valor sem exigir uma nova identidade visual.

**Decisões já tomadas (fora de negociação):**

- Modernizar o package `password_check` para a versão estável atual do Flutter.
- Melhorar a performance do `PasswordChecklist`.
- Evoluir a estilização sem quebrar a API 2.x.
- Suportar Flutter 3.41 ou superior.
- Preservar atualização visual imediata e notificar o consumidor somente quando a validade global mudar.
- Usar defaults sensíveis ao tema, preservando customizações explícitas.
- Adotar um contrato de qualidade mensurável.

---

## 12. Riscos e Pontos de Atenção

- **Risco de produto / aceitação**: alterações nos defaults visuais surpreenderem consumidores → mitigar preservando overrides e documentando diferenças.
- **Risco de escopo**: transformar modernização em redesenho completo → mitigar limitando a primeira versão a defaults sensíveis ao tema.
- **Risco técnico ou operacional**: matriz declarada divergir da realmente validada → mitigar tratando compatibilidade como critério verificável de release.
- **Risco de privacidade / segurança / compliance**: N/A — a feature não amplia coleta, persistência nem exposição de senhas.

---

## 13. Dúvidas em Aberto

1. [DÚVIDA] Qual patch exato da série Flutter 3.41 será usado como piso na matriz de validação?
2. [DÚVIDA] Quais critérios objetivos de acessibilidade visual serão exigidos para os defaults?
3. [DÚVIDA] A modernização será publicada como versão minor da linha 2.x ou acompanhada por outro plano de versionamento?

---

## 14. Síntese do Brainstorm

- **Absorvido no escopo inicial**: janela Flutter 3.41+, notificações apenas por mudança global, defaults sensíveis ao tema e contrato mensurável de qualidade.
- **Descartado com justificativa**: mínimo legado, Flutter 3.44 exclusivo, modos públicos de callback e redesign opinativo por custo ou risco desproporcional.
- **Adiado para v2/v3**: variantes visuais prontas e eventual ciclo público de preview.
- **Provocações que mudaram o rumo**: compatibilidade passou de “última versão” para uma janela verificável; performance passou de otimização genérica para resultado observável.

---

## 15. Recomendação de Framework

### 15.1 Complexidade Observada

| Dimensão | Valor detectado | Confirmação |
|---|---|---|
| Amplitude — # rumos/US que sobreviveram | 4+ | confirmado |
| Personas | dev+1 | inferido |
| Novidade | incremento | confirmado |
| Decisão arquitetural transversal nova? | sim — baseline de SDK suportado | inferido |

### 15.2 Framework Recomendado

**Escolhido**: `SDD`

**Justificativa:** os quatro rumos sobreviveram à convergência e atravessam contrato público, compatibilidade, comportamento e experiência visual. A definição de Flutter 3.41+ como baseline também é uma decisão transversal de manutenção, justificando rastreabilidade formal.

### 15.3 Alternativas Consideradas

**Por que NÃO miniSpec:** embora a mudança seja incremental e localizada, quatro rumos independentes e uma decisão transversal nova tornam o Scope compacto insuficiente para explicitar todos os critérios e trade-offs.

**Por que NÃO TaskCard:** uma tarefa única misturaria migração, comportamento, experiência visual e evidências de qualidade, reduzindo a rastreabilidade e a separação de riscos.

### 15.4 Próximo Passo

```bash
/agent-spec-adr-create "Suportar Flutter 3.41 ou superior como baseline do package"
/agent-spec-sdd-generate-prd "Modernização Flutter, performance e estilização do password_check"
```

### 15.5 Quando Reconsiderar a Recomendação

- **Upgrade**: N/A — SDD já é o framework mais completo; replanejar se surgirem novas personas, plataformas ou ruptura da API 2.x.
- **Downgrade**: considerar miniSpec se o escopo for reduzido a no máximo dois rumos sem decisão transversal; considerar TaskCard se restar apenas a atualização do SDK.

---

## 16. Checklist Final

- [x] Ideia resumida em uma frase clara
- [x] Esqueleto com quatro ramos validado pelo usuário
- [x] Árvore de rumos com alternativas, exemplos, viabilidade e convergência
- [x] Rumos fora do escopo identificados
- [x] Problema, público, escopo inicial e fora do escopo delimitados
- [x] Ancoramento preenchido com capacidades e ADR concretas
- [x] Inferências marcadas como hipóteses e dúvidas objetivas listadas
- [x] Síntese registra decisões absorvidas, descartadas e adiadas
- [x] Complexidade preenchida
- [x] Framework recomendado e justificado
- [x] Alternativas explicam por que não usar frameworks menores
- [x] Comandos dos próximos passos registrados
- [x] Gatilhos de reclassificação listados
- [x] Pronto para alimentar PRD
