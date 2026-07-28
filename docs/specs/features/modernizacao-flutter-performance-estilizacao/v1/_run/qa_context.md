# QA Context — Modernização Flutter, performance e estilização

## Stack e suíte

- Flutter/Dart para iOS, Android e Web.
- Framework: `flutter_test`, `testWidgets` e `WidgetTester`.
- Comando: `flutter test`.
- Suíte canônica: `test/password_checklist_test.dart`.
- Fixture: `TextEditingController` novo por teste dentro de `MaterialApp`/`Scaffold`.
- Mocks: nenhum; os widget tests exercitam árvore Flutter e controller reais.

## Componentes

| Componente | Camada | Responsabilidade |
|---|---|---|
| `PasswordChecklist` | UI | Calcular regras, renderizar estados e emitir validade global |
| `PasswordRuleItem` | Modelo público de UI | Entregar contexto imutável ao `itemBuilder` |
| `PasswordChecklistMessages` | Utilitário público | Manter mensagens padrão pt-BR |
| Example | Aplicativo demonstrativo | Comprovar integração e customização do package |
| CI | Integração/packaging | Validar package e example em Flutter 3.41.0 e 3.44.7 |

## Fluxos críticos

1. `initState` registra o listener, calcula a validade, emite exatamente uma vez e armazena a baseline.
2. Edições recalculam todas as regras e atualizam a UI; callback posterior ocorre somente em transição da validade global.
3. `didUpdateWidget` remove/adiciona listener ao trocar controller e recalcula ao mudar controller, flags `check*`, `minCharacters` ou `specialCharactersRegex`.
4. Renderização respeita `itemBuilder` → layout padrão e `customIconBuilder` → `customIcon` → `Checkbox`.
5. O layout padrão agrupa indicador e mensagem com `MergeSemantics`.

## Mapa CA → CT

| CA | CT |
|---|---|
| CA-01, CA-02, CA-10 | CT-001 |
| CA-03 | CT-003 |
| CA-04, CA-05 | CT-004 |
| CA-06 | CT-005 |
| CA-07 | CT-006 |
| CA-08 | CT-007 |
| CA-09 | CT-008 |
| CA-11 | CT-002, CT-006 |

## Casos persistidos

- CT-001: matriz 3.41.0/3.44.7 executa analyze, tests e builds Web/Android/iOS com código 0 e sem job anterior a 3.41.
- CT-002: API 2.x, controller e configuração dinâmica preservam widgets, listener e validade observáveis.
- CT-003: `senha` → `senha1` altera Checkbox e mantém eventos exatamente `[false]`.
- CT-004: montagem e transições produzem exatamente `[false, true, false]`.
- CT-005: temas claro/escuro mantêm verde+bold e vermelho normal.
- CT-006: hooks explícitos vencem defaults na hierarquia pública.
- CT-007: seis mensagens em escala 2.0/viewport 320 e `tester.takeException() == null`.
- CT-008: um nó por regra contém label e checked true/false.

## Arquivos relevantes

- `.github/workflows/ci.yml`
- `pubspec.yaml`
- `example/pubspec.yaml`
- `lib/widgets/password_checklist.dart`
- `test/password_checklist_test.dart`
- `example/lib/main.dart`
- `README.md`
- `CHANGELOG.md`
