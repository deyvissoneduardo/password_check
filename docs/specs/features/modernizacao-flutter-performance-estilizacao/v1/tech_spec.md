# TECH_SPEC -- Especificação Técnica (Mobile)

## 1. Identificação
- **Feature/Projeto**: password_check
- **Variante**: mobile
- **Plataformas Alvo**: iOS + Android + Web
- **Stack**: Flutter
- **Autor**: DeyvissonEduardo
- **Data**: 2026-07-26
- **Versão da Spec**: v1
- **Versão-alvo do Package**: 2.1.0
- **Status**: Aprovado
- **PRD Relacionado**: `docs/prds/features/modernizacao-flutter-performance-estilizacao/v1/prd.md`
- **Design Relacionado**: —

---

## 2. Resumo Técnico da Solução

O package permanece composto por um `PasswordChecklist` stateful e autocontido, sem novas camadas ou dependências. A validação inicial continua emitindo uma vez para preservar o contrato 2.x e estabelece a baseline; alterações posteriores recalculam e renderizam todas as regras, mas `onValidationChanged` só é chamado quando a validade global muda. A baseline de SDK sobe para Flutter 3.41/Dart 3.11, e uma matriz de CI reproduzível valida Flutter 3.41.0 e 3.44.7. Defaults e hooks visuais 2.x são preservados literalmente conforme a ADR-0001, com testes adicionais de semântica e escala de texto.

---

## 3. Arquitetura da Solução

### 3.1 Visão Geral

```text
TextEditingController
        │ listener
        ▼
_PasswordChecklistState
  ├── calcula estados das regras
  ├── atualiza UI via setState
  ├── emite uma vez e registra a baseline inicial
  └── depois emite callback apenas em transição real
        │
        ▼
PasswordChecklist → MergeSemantics(Checkbox + Text) ou hooks customizados
```

Não há BLoC, ViewModel, repository, DataSource, bridge nativa ou serviço remoto.

### 3.2 Componentes / Telas

| Tela / Widget | Responsabilidade | Camada |
|---------------|------------------|--------|
| `PasswordChecklist` | Validar texto, renderizar regras e emitir transições globais | UI |
| `PasswordRuleItem` | Expor contexto imutável ao `itemBuilder` | Modelo público de UI |
| `PasswordChecklistMessages` | Fornecer mensagens padrão pt-BR | Utilitário público |
| Example | Demonstrar integração 2.x e customização acessível | Aplicativo de exemplo |

### 3.3 Camadas e Interações

1. O consumidor fornece um `TextEditingController`.
2. `initState` registra o listener, calcula a validade inicial, emite uma vez e armazena essa baseline.
3. Cada alteração do controller recalcula as regras e atualiza a árvore no mesmo ciclo.
4. A validade global é comparada com a última validade calculada; apenas transições emitem `onValidationChanged`.
5. `didUpdateWidget` detecta troca de controller, remove o listener antigo, registra o novo e recalcula a UI.
6. O mesmo lifecycle recalcula quando flags `check*`, `minCharacters` ou `specialCharactersRegex` mudarem; em ambos os casos só emite se a validade global mudar.
7. A renderização mantém a hierarquia existente: `itemBuilder` → layout padrão; `customIconBuilder` → `customIcon` → `Checkbox`.
8. No layout padrão, `MergeSemantics` agrupa indicador e mensagem em um único nó acessível; layouts customizados assumem essa responsabilidade.

### 3.4 Visão em Árvore

```text
.
├── .github
│   └── workflows
│       └── ci.yml [N]
├── docs
│   ├── adr
│   │   └── 0001-evoluir-api-publica-por-extensoes-opcionais-e-hooks.md [R]
│   ├── prds
│   │   └── features/modernizacao-flutter-performance-estilizacao/v1/prd.md [R]
│   └── specs
│       └── features/modernizacao-flutter-performance-estilizacao/v1
│           └── pre-refinement.md [R]
├── example
│   ├── lib
│   │   └── main.dart [M]
│   ├── analysis_options.yaml [R]
│   └── pubspec.yaml [M]
├── lib
│   ├── password_check.dart [R]
│   ├── src
│   │   ├── password_rule.dart [R]
│   │   └── validation_item.dart [R]
│   └── widgets
│       └── password_checklist.dart [M]
├── test
│   └── password_checklist_test.dart [M]
├── CHANGELOG.md [M]
├── README.md [M]
├── analysis_options.yaml [R]
└── pubspec.yaml [M]
```

Legenda: `[N]` Novo &nbsp; `[M]` Modificado &nbsp; `[R]` Referência

### 3.5 Arquivos a Criar

| Arquivo | Descrição | Camada |
|---------|-----------|--------|
| `.github/workflows/ci.yml` | Matriz Flutter 3.41.0/3.44.7, análise, testes e builds | CI |

### 3.6 Arquivos a Modificar

| Arquivo | Modificação | Motivo |
|---------|-------------|--------|
| `pubspec.yaml` | Versão `2.1.0`, Dart `>=3.11.0 <4.0.0`, Flutter `>=3.41.0` e `flutter_lints ^6.0.0` | Release, baseline e tooling |
| `example/pubspec.yaml` | Dart `>=3.11.0 <4.0.0` e `flutter_lints ^6.0.0` | Alinhar o example à mesma baseline |
| `lib/widgets/password_checklist.dart` | Emissão inicial preservada, callbacks posteriores deduplicados, recomputação em `didUpdateWidget` e `MergeSemantics` | Performance comportamental, lifecycle e a11y |
| `test/password_checklist_test.dart` | CT-002 a CT-008; preservar init e validar deduplicação, controller e configuração dinâmica | Regressão e contrato |
| `example/lib/main.dart` | Demonstrar integração preservada e customização de contraste | Evidência de adoção |
| `README.md` | Compatibilidade, callback, defaults, a11y e migração | Contrato público |
| `CHANGELOG.md` | Registrar mudanças da linha 2.x | Release |

### 3.7 Arquivos de Referência (somente leitura)

| Arquivo | Motivo da Consulta |
|---------|--------------------|
| `lib/password_check.dart` | Verificar barrel público |
| `lib/src/password_rule.dart` | Preservar enum e mensagens |
| `lib/src/validation_item.dart` | Preservar `PasswordRuleItem` |
| `docs/adr/0001-evoluir-api-publica-por-extensoes-opcionais-e-hooks.md` | Conformidade literal |
| `docs/prds/features/modernizacao-flutter-performance-estilizacao/v1/prd.md` | CA e US |
| `docs/specs/features/modernizacao-flutter-performance-estilizacao/v1/pre-refinement.md` | Decisões de discovery |
| `analysis_options.yaml` | Confirmar lint set raiz sem supressões novas |
| `example/analysis_options.yaml` | Confirmar lint set do example sem supressões novas |

---

## 4. Fluxos de Interface

### 4.1 Mapa de Telas / Rotas

| Rota | Tela | Acesso | Descrição |
|------|------|--------|-----------|
| N/A | `PasswordChecklist` embutido | Composição pelo consumidor | O package fornece widget, não rota |
| `/` do example | Tela demonstrativa | Inicial | Exercita integração e customizações |

### 4.2 Navegação e Deep Links

N/A — o package não controla navegação, rotas ou deep links.

---

## 5. Comportamento Visual e Estados da UI

### 5.1 Estados por Tela / Componente

| Componente | Loading | Sucesso | Erro | Vazio | Offline |
|------------|---------|---------|------|-------|---------|
| `PasswordChecklist` | N/A — cálculo síncrono | Regra atendida: `Colors.green`, texto bold e `Checkbox` marcado | Regra pendente: `Colors.red`, texto normal e `Checkbox` desmarcado | Sem regras habilitadas: coluna sem itens e validade baseline `true` | N/A — sem rede |

Defaults não reagem ao `ThemeData`, em conformidade com a ADR-0001. Customizações explícitas continuam prevalecendo.

### 5.2 Transições e Feedback Visual

- Cada edição atualiza imediatamente os indicadores.
- Não haverá animação, gesto, haptic feedback, snackbar ou motion novo.
- `MergeSemantics` une a mensagem ao estado marcado/desmarcado em um único nó; `checked` distingue condições além da cor.
- Builders customizados assumem responsabilidade pelo layout e pela semântica que substituem.

---

## 6. Gestão de Estado

### 6.1 Solução Escolhida

Manter `StatefulWidget` + `setState`. O estado é local, efêmero e restrito a seis booleanos de regra e uma validade global anterior; adicionar gerenciador externo aumentaria API, dependências e custo sem benefício proporcional.

### 6.2 Estrutura de Stores / BLoCs

| Unidade | Estado Gerenciado | Eventos / Ações |
|---------|-------------------|-----------------|
| `_PasswordChecklistState` | Regras individuais e última validade global | Listener do `TextEditingController` |

### 6.3 Persistência de Estado

N/A — nenhum estado é persistido; o texto pertence ao controller do consumidor.

---

## 7. Integração com APIs

### 7.1 Endpoints Consumidos

N/A — não há comunicação de rede.

### 7.2 Contratos / DTOs

N/A — não há DTOs remotos.

### 7.3 Cliente HTTP

N/A — nenhuma dependência HTTP, interceptador, autenticação, logging ou retry.

---

## 8. Sincronização de Dados (Offline-First)

### 8.1 Estratégia de Sincronização

N/A — processamento integralmente local e síncrono.

### 8.2 Banco Local

N/A — sem banco, box ou collection.

### 8.3 Resolução de Conflitos

N/A — não há dados sincronizados.

### 8.4 Versionamento de Schema Local

N/A — não há schema persistente.

---

## 9. Integração com Hardware

### 9.1 Capacidades Necessárias

N/A — câmera, Bluetooth, localização, biometria, NFC e impressora não são usados.

### 9.2 Plugins / SDKs

N/A — nenhum plugin de hardware.

### 9.3 Configurações Específicas

N/A — nenhuma permissão, capability, entitlement ou alteração nativa.

---

## 10. Gerenciamento de Erros

| Tipo | Origem | Tratamento UI | Fallback |
|------|--------|---------------|----------|
| Configuração visual inadequada ao contraste | Cores fornecidas pelo consumidor ou defaults em fundo incompatível | Documentar customização | `validColor`, `invalidColor`, estilos ou builders |
| Builder customizado sem semântica | Consumidor | Documentar responsabilidade | Usar indicador padrão ou adicionar `Semantics` no builder |

Não haverá captura global, Sentry ou Crashlytics: o package não possui falhas assíncronas ou integrações externas.

---

## 11. Segurança

### 11.1 Storage Seguro

N/A — senha e estado não são persistidos pelo package.

### 11.2 Detecção de Ambiente Inseguro

N/A — sem ação sensível ou segredo gerenciado.

### 11.3 Comunicação

N/A — sem comunicação de rede.

### 11.4 Validação de Input

O texto é lido localmente do controller e comparado com regras/regex configuradas; não é enviado, logado nem armazenado. A feature não altera regras de senha existentes.

---

## 12. Performance

### 12.1 Métricas Alvo

- Inicialização: exatamente um callback com a validade inicial.
- Mudança sem transição global: zero callbacks e UI atualizada no próximo `pump`.
- Transição global: exatamente um callback.
- Cold start, FPS, memória e bateria: N/A — widget síncrono sem I/O, animação ou tarefa pesada.

### 12.2 Estratégias

- Calcular, emitir uma vez e armazenar a validade inicial como baseline compatível.
- Recalcular regras uma vez por evento do controller.
- Atualizar UI para toda mudança de regra.
- Comparar o booleano global anterior antes de emitir o callback.
- Ao trocar o controller, rebindar o listener em `didUpdateWidget` e aplicar a mesma comparação global.
- Ao mudar flags `check*`, `minCharacters` ou `specialCharactersRegex`, recalcular no mesmo lifecycle sem aguardar nova digitação.
- Não adicionar debounce: atrasaria feedback e seria desnecessário para seis verificações locais.

### 12.3 Tamanho do App

Sem nova dependência runtime; impacto esperado no bundle é desprezível. Builds do example validam tree-shaking e compatibilidade.

---

## 13. Internacionalização (i18n)

### 13.1 Idiomas Suportados

- Default: pt-BR.
- Adicionais: fornecidos pelo consumidor através das mensagens opcionais existentes.

### 13.2 Solução

Manter `PasswordChecklistMessages` e os parâmetros de mensagem atuais. Não adicionar `intl`, ARB ou nova API.

### 13.3 Considerações Regionais

N/A para data, moeda e pluralização. Mensagens customizadas devem suportar expansão de texto e RTL por composição do aplicativo consumidor.

---

## 14. Acessibilidade (a11y)

### 14.1 Padrão Alvo

Semântica compatível com VoiceOver, TalkBack e leitores de tela Web; escala de texto 2.0 sem overflow. WCAG AA de contraste é responsabilidade do consumidor, pois os defaults 2.x são preservados.

### 14.2 Práticas Aplicadas

- Preservar texto completo em `Expanded`, permitindo quebra de linha.
- Agrupar `Checkbox` e `Text` com `MergeSemantics`, expondo mensagem e estado marcado/desmarcado em um único nó.
- Manter texto e indicador, sem depender somente de cor.
- Documentar que `customIcon`, `customIconBuilder` e `itemBuilder` devem fornecer semântica adequada quando substituírem o padrão.

### 14.3 Auditoria

- Automatizada: `SemanticsTester`, escala 2.0 e viewport 320.
- Manual: VoiceOver no iOS, TalkBack no Android e leitor de tela no Web.
- Sem golden tests; usar assertions semânticas e de propriedades.

---

## 15. Feature Flags

### 15.1 Solução

N/A — mudança lançada diretamente na linha 2.x, sem flag build-time ou runtime.

### 15.2 Flags Envolvidas

N/A — nenhuma flag.

---

## 16. Mapeamento de User Stories para Definições Técnicas

| User Story | Definição Técnica | Componentes Envolvidos |
|------------|-------------------|------------------------|
| US-01 | Constraints Dart/Flutter e matriz CI 3.41.0/3.44.7 com builds Web, Android e iOS | `pubspec.yaml`, CI, example |
| US-02 | Emissão inicial compatível e comparação de validade global antes dos callbacks posteriores | `PasswordChecklist`, testes |
| US-03 | Defaults 2.x preservados, precedência de hooks, escala 2.0 e semântica checked | `PasswordChecklist`, `PasswordRuleItem`, testes, README |
| US-04 | Contrato público exercitado pelo example, regressão automatizada e documentação de migração | CI, testes, README, CHANGELOG |

---

## 17. Dependências Externas

| Tipo | Nome | Versão | Plataforma | Motivo |
|------|------|--------|------------|--------|
| Framework | Flutter SDK | `>=3.41.0` | Cross | Baseline do package |
| Linguagem | Dart SDK | `>=3.11.0 <4.0.0` | Cross | Compatível com Flutter 3.41 |
| Teste | `flutter_test` | SDK | Cross | Widget tests existentes |
| Tooling | `flutter_lints` | `^6.0.0` | Cross | Lints oficiais compatíveis com a baseline |
| State/HTTP/DB/Hardware | N/A | N/A | N/A | Não aplicável |

---

## 18. Estratégia de Testes

> **Resumo**: 8 casos | Componentes: 5 | Integração: 1 | Acessibilidade: 2 | E2E: 0
> **Padrão**: `flutter_test`, `testWidgets`, árvore Flutter real e zero mocks.

### Rastreabilidade: Critérios de Aceite → Testes

| CA | Descrição Resumida | Testes |
|----|--------------------|--------|
| CA-01 | Baseline 3.41 | CT-001 |
| CA-02 | Stable posterior | CT-001 |
| CA-03 | UI imediata sem callback redundante | CT-003 |
| CA-04 | Transição para válido | CT-004 |
| CA-05 | Transição para inválido | CT-004 |
| CA-06 | Defaults 2.x preservados | CT-005 |
| CA-07 | Personalizações prevalecem | CT-006 |
| CA-08 | Texto ampliado | CT-007 |
| CA-09 | Estado além da cor | CT-008 |
| CA-10 | Versões anteriores fora da matriz | CT-001 |
| CA-11 | API 2.x sem migração | CT-002, CT-006 |

### 18.1 Testes Unitários

#### Widget: `PasswordChecklist` (`test/password_checklist_test.dart`)

| CT | Teste | CA | Objetivo | Input | Expected | Setup |
|----|-------|----|----------|-------|----------|-------|
| CT-002 | preserva_api_publica_2x | CA-11 | Preservar parâmetros, tipos, hooks e lifecycle público | Usos 2.x + troca de controller/configuração | Widgets, ordem, cores, estilos, listener e validade exatos | — |
| CT-003 | atualiza_regra_sem_callback_redundante | CA-03 | Atualizar regra sem repetir o estado global inicial | `senha` → `senha1` | Checkbox false→true; eventos permanecem `[false]` | — |
| CT-004 | emite_inicial_e_transicoes_globais | CA-04, CA-05 | Emitir no init e uma vez por transição posterior | sequência inválida/válida | eventos `[false, true, false]` | — |
| CT-005 | preserva_defaults_2x_em_qualquer_tema | CA-06 | Defaults independem do ThemeData | claro/escuro | verde+bold; vermelho normal | — |
| CT-006 | personalizacoes_prevalecem | CA-07, CA-11 | Preservar hierarquia de hooks | valores sentinela | personalizações exatas | — |
| CT-007 | suporta_texto_ampliado | CA-08 | Evitar perda/overflow em escala 2.0 | viewport 320, 6 regras | 6 mensagens; sem exceção | — |
| CT-008 | expoe_item_semantico_unificado | CA-09 | Associar mensagem e estado atendido/pendente além da cor | `senha1` | um nó por regra com label + checked true/false | — |

### 18.2 Testes de Integração

#### Package + example + SDK (`.github/workflows/ci.yml`)

Setup: jobs Flutter 3.41.0/3.44.7 e runner macOS para iOS.

| CT | Teste | CA | Objetivo | Fluxo | Validação | Setup |
|----|-------|----|----------|-------|-----------|-------|
| CT-001 | valida_matriz_e_builds | CA-01, CA-02, CA-10 | Mesma API analisa, testa e compila somente na matriz suportada | resolve → analyze → test → build | código 0, artefatos Web/Android/iOS e ausência de job anterior a 3.41 | — |

### 18.3 Testes End-to-End (E2E)

N/A — o projeto não possui framework E2E e introduzi-lo não agrega valor proporcional. A árvore real de widgets e o example compilado cobrem o contrato; leitores de tela recebem auditoria manual.

### 18.4 Cenários de Erro

| Cenário | CA | Objetivo | Trigger | UI Esperada |
|---------|----|----------|---------|-------------|
| Mudança inválida→inválida | CA-03 | Impedir callback redundante após a emissão inicial | `senha` → `senha1` | Regra atualizada; eventos permanecem `[false]` |
| Tema com tokens diferentes | CA-06 | Impedir mudança acidental de defaults | ThemeData sentinela | Defaults 2.x inalterados |
| Builder sem semântica | CA-09 | Delimitar responsabilidade | Layout substituído | Responsabilidade documentada ao consumidor |

Casos não automatizados: SDK anterior a 3.41, contraste AA universal, leitores de tela E2E e goldens. A justificativa completa está em `_run/test-cases.json`.

---

## 19. Riscos Técnicos

| Risco | Probabilidade | Impacto | Mitigação |
|-------|---------------|---------|-----------|
| Deduplicação posterior alterar dependência em callbacks repetidos | Média | Médio | Preservar callback inicial; CHANGELOG, README e testes de transição |
| Troca de controller ou regra após montagem deixar estado obsoleto | Média | Alto | `didUpdateWidget` obrigatório + testes de rebind e recomputação de configuração |
| Defaults fixos não atingirem contraste no tema consumidor | Média | Médio | Documentar customizações e responsabilidade |
| Segundo eixo da matriz ficar obsoleto | Média | Médio | Fixar 3.41.0 como piso e atualizar 3.44.7 somente por mudança revisada |
| Build iOS exigir assinatura | Baixa | Médio | `flutter build ios --no-codesign` em macOS |
| Lint set 6.0.0 revelar findings novos | Alta | Baixo | Corrigir produção/example; não desabilitar regras para obter CI verde |

---

## 20. Observações Técnicas

### ADRs Aplicáveis nesta Feature

- **ADR-0001 — APLICÁVEL** às seções 3, 5, 6, 14 e 16.
  - Conformidade literal: nenhum parâmetro obrigatório é adicionado; todos os hooks progressivos existentes permanecem.
  - Conformidade literal: `Colors.green`, `Colors.red`, estilos, ícones, ordenação, regex e builders mantêm defaults e precedência 2.x.
  - A emissão inicial documentada é preservada; apenas repetições posteriores sem mudança global são eliminadas, sem ampliar a superfície pública.

### Versionamento da Entrega

- Publicar como `2.1.0`.
- Ambientes abaixo de Flutter 3.41 não resolvem `2.1.0` e permanecem aptos a usar `2.0.0`; não há suporte legado prometido para a nova release.
- README e CHANGELOG devem destacar a nova baseline antes das mudanças comportamentais.

### Candidatos a ADR

- Baseline Flutter 3.41: candidato parcial (`build`, `cross-cutting`). C1 e C2 passam; C3 pode passar. C4 falhou por confirmação humana anterior e, portanto, não deve gerar ADR; o constraint fica nesta spec e no `pubspec.yaml`.
- Deduplicação do callback: decisão local do widget, sem transversalidade; não é candidata a ADR.

### Fontes externas verificadas

- Flutter 3.41 foi lançado em fevereiro de 2026 com Dart 3.11.
- Flutter 3.44.7 é o segundo eixo reproduzível da matriz na elaboração desta spec; futuras atualizações são explícitas.

---

## 21. Checklist Final

- [x] Variante mobile e plataformas registradas
- [x] Todas as US mapeadas
- [x] Arquitetura, componente e interações definidos
- [x] Arquivos envolvidos completos
- [x] Estados visuais e defaults compatíveis definidos
- [x] Estado local e persistência N/A definidos
- [x] APIs, offline e hardware marcados N/A com justificativa
- [x] Erros, segurança e performance definidos
- [x] i18n e a11y definidos
- [x] Feature flags N/A
- [x] Dependências externas listadas
- [x] Estratégia delegada ao `agent-spec-qa-test-generator`
- [x] Todos os CA cobertos; CTs únicos
- [x] ADR-0001 confrontada literalmente
- [x] Riscos e mitigações registrados
- [x] Pronto para geração das TASKS após aprovação
