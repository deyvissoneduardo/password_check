# PRD -- Product Requirements Document (O QUE / POR QUÊ)

## 1. Metadados
- **Nome da Feature/Projeto**: password_check
- **Responsável/Autor**: DeyvissonEduardo
- **Data**: 2026-07-26
- **Versão**: v1
- **Status**: Aprovado
- **Relacionados**:
  - `docs/specs/features/modernizacao-flutter-performance-estilizacao/v1/pre-refinement.md`
  - `docs/adr/0001-evoluir-api-publica-por-extensoes-opcionais-e-hooks.md`

---

## 2. Contexto & Motivação
- **Qual problema ou dor existe hoje?** O package declara uma janela de compatibilidade antiga e produz notificações globais repetidas durante a digitação.
- **Como funciona atualmente?** O feedback visual acompanha a digitação, mas o consumidor pode receber repetidamente o mesmo estado global; a personalização visual existente precisa continuar previsível e acessível.
- **Por que isso precisa ser resolvido agora?** A distância entre a compatibilidade declarada e as versões atuais aumenta a incerteza e o custo de manutenção.
- **Quem sofre o impacto do problema?** Desenvolvedores que integram o package e seus mantenedores.

---

## 3. Objetivo da Feature
- Modernizar o package para uma janela verificável de compatibilidade iniciada na versão 3.41 da plataforma suportada. `[DELEGAR_TECH_SPEC]`
- Manter feedback visual imediato enquanto elimina notificações globais redundantes.
- Preservar os defaults e as personalizações visuais da API 2.x, melhorando a semântica acessível sem mudança visual automática.
- Entregar a modernização como atualização compatível da linha pública 2.x.

---

## 4. Escopo
### 4.1 O que está incluído (dentro do O QUE)
- [ ] Estabelecer suporte verificável a partir da versão 3.41 e nas versões estáveis posteriores.
- [ ] Preservar a atualização visual imediata durante a digitação.
- [ ] Notificar o consumidor apenas quando a validade global mudar.
- [ ] Preservar defaults, personalizações explícitas e integrações válidas da API 2.x.
- [ ] Validar escala de texto e comunicação de estado acessíveis.
- [ ] Disponibilizar evidências de compatibilidade, regressão, comportamento, acessibilidade e migração.

### 4.2 O que está explicitamente fora do escopo
- [ ] Suporte a versões anteriores à 3.41.
- [ ] Novas regras de senha ou alteração das regras existentes.
- [ ] Modos públicos configuráveis para a frequência de notificações.
- [ ] Defaults automáticos sensíveis ao tema, variantes visuais prontas ou renovação visual opinativa.
- [ ] Ruptura da API pública 2.x.
- [ ] Ciclo público prolongado de pré-lançamento.

---

## 5. Usuários & Personas
- **Usuário principal**: desenvolvedor sênior que integra o package em formulários de senha.
- **Objetivo**: adotar uma versão moderna, rápida e personalizável sem refazer integrações válidas.
- **Dores resolvidas**: compatibilidade incerta, notificações redundantes e necessidade de evolução sem regressão visual.
- **Usuário secundário**: mantenedor do package, responsável por sustentar uma promessa de compatibilidade verificável.

### 5.1 Histórias de Usuário (User Stories)
- **US-01**: Como desenvolvedor sênior integrador, quero adotar o package em ambientes a partir da versão 3.41 para atender versões modernas dentro de uma janela de compatibilidade verificável.
- **US-02**: Como desenvolvedor sênior integrador, quero receber notificações apenas quando a validade global mudar para evitar processamento redundante sem perder o feedback visual imediato.
- **US-03**: Como desenvolvedor sênior integrador, quero defaults e personalizações visuais preservados, com semântica acessível, para atualizar o package sem regressão visual ou de uso assistivo.
- **US-04**: Como mantenedor do package, quero comprovar compatibilidade, regressão e acessibilidade para publicar a modernização com confiança e sem romper a linha 2.x.

---

## 6. Regras de Negócio (alto nível)
- **RN-01** -- A compatibilidade suportada começa na versão 3.41 e abrange as versões estáveis posteriores validadas.
- **RN-02** -- O feedback visual das regras deve permanecer imediato durante a digitação.
- **RN-03** -- O consumidor deve ser notificado somente quando a validade global mudar.
- **RN-04** -- Personalizações explícitas do consumidor prevalecem sobre os defaults visuais.
- **RN-05** -- O estado de uma regra não pode depender exclusivamente de cor.
- **RN-06** -- A modernização deve preservar as integrações válidas da API pública 2.x.
- **RN-07** -- O consumidor é responsável por fornecer cores com contraste adequado ao seu tema quando os defaults preservados não atenderem ao contexto visual.

---

## 7. Fluxo Comportamental (não técnico)
### 7.1 Fluxo Principal
1. O desenvolvedor integra ou atualiza o package em um aplicativo compatível.
2. O aplicativo apresenta o checklist usando os defaults preservados ou as personalizações fornecidas.
3. A pessoa usuária digita ou altera uma senha.
4. O checklist atualiza imediatamente o estado visual de cada regra.
5. O consumidor recebe uma notificação apenas quando a validade global muda.

### 7.2 Fluxos Alternativos
- Em ambiente anterior à versão 3.41, a adoção não é considerada suportada.
- Quando há personalização explícita, ela prevalece sobre os defaults preservados.
- Ao alternar entre temas claro e escuro, o package mantém os mesmos defaults da API 2.x, salvo personalização do consumidor.
- Com texto ampliado, o conteúdo permanece legível e utilizável.

---

## 8. Critérios de Aceite (O QUE deve acontecer)
- [ ] **CA-01**: DADO um aplicativo em ambiente 3.41 QUANDO o desenvolvedor adota o package ENTÃO a integração suportada é validada sem exigir alteração de uma integração válida da linha 2.x.
- [ ] **CA-02**: DADO um aplicativo em uma versão estável posterior à 3.41 QUANDO o desenvolvedor adota o package ENTÃO o comportamento público permanece compatível e validado.
- [ ] **CA-03**: DADO que a senha continua globalmente inválida QUANDO a pessoa altera caracteres e regras individuais mudam ENTÃO o checklist atualiza o feedback visual imediatamente e não repete a notificação global de estado inválido.
- [ ] **CA-04**: DADO que a validade global está inválida QUANDO a senha passa a cumprir todas as regras ENTÃO o consumidor recebe exatamente uma notificação de estado válido.
- [ ] **CA-05**: DADO que a validade global está válida QUANDO a senha deixa de cumprir qualquer regra ENTÃO o consumidor recebe exatamente uma notificação de estado inválido.
- [ ] **CA-06**: DADO um aplicativo sem personalização explícita QUANDO o checklist é exibido em temas claro e escuro ENTÃO cores e estilos padrão permanecem compatíveis com a API 2.x, sem mudança automática baseada no tema.
- [ ] **CA-07**: DADO um aplicativo com cores, estilos, ícones ou builders explícitos QUANDO o checklist é exibido ENTÃO essa personalização prevalece sobre os defaults sem alterar as demais integrações válidas.
- [ ] **CA-08**: DADO que a escala de texto está ampliada QUANDO o checklist é exibido ENTÃO regras, estados e mensagens permanecem legíveis e utilizáveis.
- [ ] **CA-09**: DADO qualquer regra atendida ou pendente QUANDO seu estado é apresentado ENTÃO a distinção não depende exclusivamente de cor.
- [ ] **CA-10**: DADO um ambiente anterior à versão 3.41 QUANDO se avalia a matriz declarada ENTÃO esse ambiente é identificado como não suportado, sem ampliar a promessa de compatibilidade.
- [ ] **CA-11**: DADO uma integração válida da API 2.x QUANDO o consumidor atualiza para a modernização ENTÃO seus usos públicos existentes continuam funcionando sem migração obrigatória.

---

## 9. Restrições & Considerações
- A baseline suportada é a versão 3.41; versões anteriores ficam fora da promessa de compatibilidade.
- A entrega deve permanecer compatível com a linha pública 2.x.
- A especificação técnica definirá como a matriz de versões será validada. `[DELEGAR_TECH_SPEC]`
- Defaults e personalizações explícitas devem permanecer compatíveis com a API 2.x, conforme a ADR-0001.
- O widget deve suportar escala de texto ampliada e comunicação de estado sem dependência exclusiva de cor.
- Contraste WCAG AA deve ser garantido pelo consumidor ao configurar cores adequadas ao tema; o package não altera automaticamente os defaults para impor contraste.
- A feature não amplia coleta, persistência ou exposição de senhas.

---

## 10. Métricas de Sucesso
- 100% da matriz suportada aprovada, cobrindo a versão 3.41 e a série estável atual.
- Zero notificações globais redundantes enquanto a validade não muda.
- Atualização visual imediata preservada durante a digitação.
- Zero regressões nas integrações válidas da API pública 2.x.
- 100% dos cenários definidos para preservação dos defaults, personalizações, texto ampliado e estado sem dependência exclusiva de cor aprovados.
- Evidências de regressão, compatibilidade, acessibilidade e migração aprovadas antes da publicação.

---

## 11. Roadmap / Fases
- **Fase 1 — Compatibilidade e contrato público**: estabelecer a janela suportada e comprovar a preservação da API 2.x.
- **Fase 2 — Performance comportamental**: preservar o feedback visual imediato e eliminar notificações globais redundantes.
- **Fase 3 — Compatibilidade visual e validação**: preservar defaults e personalizações, validar acessibilidade e consolidar as evidências de qualidade.

---

## 12. Rastreabilidade de User Stories

| User Story | Descrição Resumida | Critério de Aceite Relacionado |
|------------|-------------------|-------------------------------|
| US-01 | Compatibilidade verificável a partir da versão 3.41 | CA-01, CA-02, CA-10 |
| US-02 | Feedback imediato sem notificações redundantes | CA-03, CA-04, CA-05 |
| US-03 | Compatibilidade visual, personalização e semântica acessível | CA-06, CA-07, CA-08, CA-09 |
| US-04 | Publicação confiável e compatível com a linha 2.x | CA-11 |

---

## 13. Checklist Final
- [x] PRD descreve apenas O QUE / POR QUÊ
- [x] Escopo fechado
- [x] User Stories definidas e numeradas (US-XX)
- [x] Critérios de aceite claros
- [x] Tabela de rastreabilidade preenchida
- [x] Pronto para criar o TECH_SPEC (COMO)
