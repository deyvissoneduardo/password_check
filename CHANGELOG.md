# Changelog

Todas as mudanças notáveis neste projeto serão documentadas neste arquivo.

O formato é baseado em [Keep a Changelog](https://keepachangelog.com/pt-BR/1.0.0/),
e este projeto adere ao [Versionamento Semântico](https://semver.org/lang/pt-BR/).

## [2.2.0] - 2026-12-18

### Added

- `PasswordValidator` e `PasswordValidationResult` para validar sem o widget,
  incluindo `formFieldValidator` para `TextFormField`.
- `unicodeLetters`: reconhece letras acentuadas e de outros alfabetos.
- `countGraphemes`: conta o comprimento por símbolo visível (emoji = 1).
- `PasswordValidator.extendedSpecialCharactersRegex`: qualquer pontuação ou
  símbolo Unicode.
- `PasswordChecklistEnglishMessages`: mensagens prontas em inglês.
- `useThemeColors`: usa `colorScheme.primary`/`error`, com contraste AA.
- `neutralWhenEmpty` e `neutralColor`: estado neutro antes da digitação.
- `animationDuration`: anima as transições, respeitando
  `MediaQuery.disableAnimations`.
- `showProgress` e `progressBuilder`: indicador "N de M requisitos atendidos".
- `compactIcons`: ícone compacto no lugar do Checkbox.
- `validAnnouncement` e `invalidAnnouncement`: anúncios para leitores de tela
  quando a validade geral muda.

### Fixed

- Usar `setState` em `onValidationChanged` lançava "setState() called during
  build" na primeira renderização e ao mudar a configuração. O callback passa
  a ser chamado depois do frame.
- Leitores de tela anunciavam cada regra como checkbox desativado. O item agora
  expõe apenas o estado marcado/não marcado, também com ícones customizados.

### Performance

- Expressões regulares de validação não são mais recompiladas a cada tecla.
- O checklist só reconstrói quando alguma regra muda de estado.
- O índice de `ruleOrder` é guardado em cache.

### Changed

- Baseline atualizada para Flutter 3.50 e Dart 3.14.
- Widgets Material passam a ser importados de
  `package:material_ui/material_ui.dart`, substituindo
  `package:flutter/material.dart`, descontinuado desde o Flutter 3.47.
  Adicionada a dependência `material_ui: ^1.14.0`.
- Matriz de CI atualizada para Flutter 3.50.0 e 3.50.3.
- CI executa os testes do example e exige cobertura mínima de 90%.

### Compatibility

- API pública, defaults visuais e precedência dos hooks 2.x foram preservados.
- Projetos em Flutter anterior a 3.50 podem continuar usando a 2.1.0.

## [2.1.0] - 2026-07-27

### Changed

- Baseline atualizada para Flutter 3.41 e Dart 3.11.
- `onValidationChanged` preserva a emissão inicial e deduplica emissões
  posteriores quando a validade global não muda.
- Trocas de controller e de configuração recalculam as regras imediatamente.
- O layout padrão agrupa indicador e mensagem em um único nó semântico.
- Example e documentação esclarecem defaults 2.x, contraste e responsabilidade
  de acessibilidade dos builders customizados.

### Compatibility

- API pública, parâmetros opcionais, defaults visuais e precedência dos hooks
  2.x foram preservados; não há migração obrigatória.

## [2.0.0] - 2025-02-23

### Added

- `checkOnlyNumbers` e `onlyNumbersMessage` para rejeitar senhas compostas apenas por números
- `customIconBuilder` para ícone customizado por regra
- `itemSpacing` para espaçamento entre itens (default: 8.0)
- `validTextStyle` e `invalidTextStyle` para customização de estilo de texto
- `itemBuilder` para controle total do layout de cada item
- `padding` e `margin` para layout do container
- `crossAxisAlignment` e `mainAxisAlignment` da coluna
- `ruleOrder` para ordem customizada das regras
- `specialCharactersRegex` para regex configurável de caracteres especiais
- Enums `PasswordRuleType` e classe `PasswordRuleItem` exportados
- Classe `PasswordChecklistMessages` com mensagens padrão em pt-BR

### Changed

- Validação inicial executada em `initState` para estado correto ao montar
- Ordem padrão das regras centralizada em `PasswordChecklist.defaultRuleOrder`

### Fixed

- Implementação de `checkOnlyNumbers` e `onlyNumbersMessage` (documentados no README 1.x mas ausentes no código)

## [1.0.0] - Data anterior

### Added

- Widget `PasswordChecklist` com validação em tempo real
- Regras: comprimento mínimo, caractere especial, número, maiúscula, minúscula
- Customização de cores, mensagens e ícone único
