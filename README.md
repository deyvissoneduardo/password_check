# password_check

[Português](#português) · [English](#english)

[![pub package](https://img.shields.io/pub/v/password_check.svg)](https://pub.dev/packages/password_check)
[![CI](https://github.com/deyvissoneduardo/password_check/actions/workflows/ci.yml/badge.svg)](https://github.com/deyvissoneduardo/password_check/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

Widget Flutter para exibir, validar e personalizar requisitos de senha em tempo
real, com suporte a acessibilidade e sem dependências externas.

Flutter widget for displaying, validating, and customizing password requirements
in real time, with accessibility support and no external dependencies.

<table>
<tr>
<td>

[![Demonstração 1](https://github.com/user-attachments/assets/663adf60-4b0d-4e85-997a-2ac43e85c273)](https://github.com/user-attachments/assets/663adf60-4b0d-4e85-997a-2ac43e85c273)

</td>
<td>

[![Demonstração 2](https://github.com/user-attachments/assets/382d3e2e-fc8a-401d-94c1-726c9e8baa7b)](https://github.com/user-attachments/assets/382d3e2e-fc8a-401d-94c1-726c9e8baa7b)

</td>
</tr>
</table>

## Português

### Sobre

O `password_check` fornece o widget `PasswordChecklist`, que acompanha um
`TextEditingController` e mostra quais regras da senha foram atendidas. Ele
inclui regras configuráveis, mensagens personalizadas, ordenação, builders de
ícone e item, estilos e semântica acessível.

A linha 2.x preserva a API pública existente. A versão 2.2.0 requer Flutter
3.50 ou superior e Dart 3.14 ou superior.

Consulte o [exemplo completo](example/lib/main.dart), o
[changelog](CHANGELOG.md) e a
[referência da API](https://pub.dev/documentation/password_check/latest/).

### Instalação

```bash
flutter pub add password_check
```

Ou adicione ao `pubspec.yaml`:

```yaml
dependencies:
  password_check: ^2.1.0
```

### Uso básico

```dart
import 'package:material_ui/material_ui.dart';
import 'package:password_check/password_check.dart';

final controller = TextEditingController();

PasswordChecklist(
  controller: controller,
  minCharacters: 8,
  onValidationChanged: (isValid) {
    setState(() => _isPasswordValid = isValid);
  },
);
```

O trecho deve ser usado dentro de um `StatefulWidget`. Para uma implementação
executável com o ciclo de vida do controller, consulte o
[aplicativo de exemplo](example/lib/main.dart).

`onValidationChanged` é chamado uma vez na montagem com a validade inicial.
Depois disso, o callback só é emitido quando a validade global muda, embora as
regras visuais continuem sendo atualizadas a cada edição. Trocas do controller
ou da configuração também recalculam o estado.

### Customização

```dart
PasswordChecklist(
  controller: controller,
  onValidationChanged: (_) {},
  checkOnlyNumbers: true,
  specialCharactersRegex: RegExp(r'[!@#\$%&*]'),
  validColor: Colors.teal.shade800,
  invalidColor: Colors.deepOrange.shade900,
  ruleOrder: const [
    PasswordRuleType.uppercase,
    PasswordRuleType.lowercase,
    PasswordRuleType.number,
    PasswordRuleType.minCharacters,
    PasswordRuleType.specialCharacter,
    PasswordRuleType.notOnlyNumbers,
  ],
  customIconBuilder: (ruleId, isValid) => Icon(
    isValid ? Icons.check_circle : Icons.cancel,
  ),
)
```

Os defaults visuais da linha 2.x são independentes do `ThemeData`: regras
válidas usam verde e negrito; regras inválidas usam vermelho e texto normal.
Esses defaults não atingem o contraste AA (4,5:1) sobre fundos claros. Use
`useThemeColors: true` ou forneça cores e estilos explícitos para garantir
contraste com o fundo do seu aplicativo.

### Opções da versão 2.2

Todas são opcionais e, por padrão, mantêm o comportamento 2.x.

```dart
PasswordChecklist(
  controller: controller,
  onValidationChanged: (_) {},
  useThemeColors: true, // colorScheme.primary/error, com contraste AA
  compactIcons: true, // ícone no lugar do Checkbox
  neutralWhenEmpty: true, // sem vermelho antes de digitar
  showProgress: true, // "3 de 5 requisitos atendidos"
  animationDuration: const Duration(milliseconds: 200),
  unicodeLetters: true, // É, ç, Ω contam como maiúscula/minúscula
  countGraphemes: true, // um emoji conta como 1 caractere
  specialCharactersRegex: PasswordValidator.extendedSpecialCharactersRegex,
  validAnnouncement: 'Senha válida',
  invalidAnnouncement: 'Senha inválida',
)
```

Mensagens em inglês estão em `PasswordChecklistEnglishMessages`.

Para validar sem o widget, por exemplo em um `TextFormField`:

```dart
const validator = PasswordValidator(minCharacters: 10);

TextFormField(validator: validator.formFieldValidator);

final result = validator.validate('Senha123');
result.isValid; // false
result.failedRules; // [PasswordRuleType.specialCharacter]
```

### Acessibilidade

No layout padrão, indicador e mensagem formam um único nó semântico com estado
marcado/desmarcado, sem ser anunciado como controle desativado. Com
`validAnnouncement`/`invalidAnnouncement`, leitores de tela são avisados quando
a validade geral muda. Com `customIcon`, o mesmo ícone aparece em todos os
estados; prefira `customIconBuilder` com ícones distintos. O texto permite quebra de linha e escala 2.0 em viewports
estreitos. Ao usar `itemBuilder`, o consumidor assume a responsabilidade pela
semântica do conteúdo substituído.

### Desenvolvimento

```bash
flutter pub get
flutter analyze
flutter test
```

Para executar o aplicativo de exemplo:

```bash
cd example
flutter pub get
flutter run
```

Contribuições são bem-vindas por
[issues](https://github.com/deyvissoneduardo/password_check/issues) e
[pull requests](https://github.com/deyvissoneduardo/password_check/pulls).

## English

### About

`password_check` provides the `PasswordChecklist` widget, which listens to a
`TextEditingController` and displays which password requirements are met. It
supports configurable rules, custom messages, ordering, icon and item builders,
styles, and accessible semantics.

The 2.x line preserves the existing public API. Version 2.2.0 requires Flutter
3.50 or newer and Dart 3.14 or newer.

See the [complete example](example/lib/main.dart), the
[changelog](CHANGELOG.md), and the
[API reference](https://pub.dev/documentation/password_check/latest/).

### Installation

```bash
flutter pub add password_check
```

Or add it to your `pubspec.yaml`:

```yaml
dependencies:
  password_check: ^2.1.0
```

### Basic usage

```dart
import 'package:material_ui/material_ui.dart';
import 'package:password_check/password_check.dart';

final controller = TextEditingController();

PasswordChecklist(
  controller: controller,
  minCharacters: 8,
  onValidationChanged: (isValid) {
    setState(() => _isPasswordValid = isValid);
  },
);
```

Use this snippet inside a `StatefulWidget`. For a runnable implementation with
the controller lifecycle, see the [example app](example/lib/main.dart).

`onValidationChanged` is called once on mount with the initial validity. After
that, it is emitted only when global validity changes, while individual visual
rules continue to update on every edit. Controller and configuration changes
also trigger recalculation.

### Customization

```dart
PasswordChecklist(
  controller: controller,
  onValidationChanged: (_) {},
  checkOnlyNumbers: true,
  specialCharactersRegex: RegExp(r'[!@#\$%&*]'),
  validColor: Colors.teal.shade800,
  invalidColor: Colors.deepOrange.shade900,
  ruleOrder: const [
    PasswordRuleType.uppercase,
    PasswordRuleType.lowercase,
    PasswordRuleType.number,
    PasswordRuleType.minCharacters,
    PasswordRuleType.specialCharacter,
    PasswordRuleType.notOnlyNumbers,
  ],
  customIconBuilder: (ruleId, isValid) => Icon(
    isValid ? Icons.check_circle : Icons.cancel,
  ),
)
```

The 2.x visual defaults are independent of `ThemeData`: valid rules use green
and bold text; invalid rules use red and regular text. These defaults do not
meet AA contrast (4.5:1) on light backgrounds. Use `useThemeColors: true` or
provide explicit colors and styles to guarantee contrast against your
application's background.

### Version 2.2 options

All of them are optional and keep the 2.x behavior by default.

```dart
PasswordChecklist(
  controller: controller,
  onValidationChanged: (_) {},
  useThemeColors: true, // colorScheme.primary/error, AA contrast
  compactIcons: true, // icon instead of Checkbox
  neutralWhenEmpty: true, // no red before typing
  showProgress: true, // "3 de 5 requisitos atendidos"
  animationDuration: const Duration(milliseconds: 200),
  unicodeLetters: true, // É, ç, Ω count as upper/lowercase
  countGraphemes: true, // an emoji counts as 1 character
  specialCharactersRegex: PasswordValidator.extendedSpecialCharactersRegex,
  validAnnouncement: 'Password is valid',
  invalidAnnouncement: 'Password is invalid',
)
```

English messages are available in `PasswordChecklistEnglishMessages`.

To validate without the widget, for example in a `TextFormField`:

```dart
const validator = PasswordValidator(minCharacters: 10);

TextFormField(validator: validator.formFieldValidator);

final result = validator.validate('Password1');
result.isValid; // false
result.failedRules; // [PasswordRuleType.specialCharacter]
```

### Accessibility

In the default layout, the indicator and message are merged into a single
semantic node with checked/unchecked state, without being announced as a
disabled control. With `validAnnouncement`/`invalidAnnouncement`, screen
readers are notified when overall validity changes. With `customIcon`, the same
icon is shown for every state; prefer `customIconBuilder` with distinct icons.
Text supports wrapping and 2.0 text
scaling on narrow viewports. When using `itemBuilder`, the consumer is
responsible for the semantics of the replacement content.

### Development

```bash
flutter pub get
flutter analyze
flutter test
```

To run the example application:

```bash
cd example
flutter pub get
flutter run
```

Contributions are welcome through
[issues](https://github.com/deyvissoneduardo/password_check/issues) and
[pull requests](https://github.com/deyvissoneduardo/password_check/pulls).

## Referência da API / API Reference

| Parâmetro / Parameter | Tipo / Type | Padrão / Default | Desde / Since |
|---|---|---|---|
| `controller` | `TextEditingController` | obrigatório / required | 1.0.0 |
| `onValidationChanged` | `ValueChanged<bool>` | obrigatório / required | 1.0.0 |
| `checkEightCharacters` | `bool` | `true` | 1.0.0 |
| `checkSpecialCharacter` | `bool` | `true` | 1.0.0 |
| `checkNumber` | `bool` | `true` | 1.0.0 |
| `checkUppercase` | `bool` | `true` | 1.0.0 |
| `checkLowercase` | `bool` | `true` | 1.0.0 |
| `checkOnlyNumbers` | `bool` | `false` | 2.0.0 |
| `minCharacters` | `int` | `8` | 1.0.0 |
| `specialCharactersRegex` | `RegExp?` | padrão interno / internal default | 2.0.0 |
| `validColor` | `Color?` | `Colors.green` | 1.0.0 |
| `invalidColor` | `Color?` | `Colors.red` | 1.0.0 |
| `eightCharactersMessage` | `String?` | pt-BR | 1.0.0 |
| `specialCharacterMessage` | `String?` | pt-BR | 1.0.0 |
| `numberMessage` | `String?` | pt-BR | 1.0.0 |
| `uppercaseMessage` | `String?` | pt-BR | 1.0.0 |
| `lowercaseMessage` | `String?` | pt-BR | 1.0.0 |
| `onlyNumbersMessage` | `String?` | pt-BR | 2.0.0 |
| `customIcon` | `Widget?` | `null` | 1.0.0 |
| `customIconBuilder` | `Widget? Function(String, bool)?` | `null` | 2.0.0 |
| `itemSpacing` | `double` | `8.0` | 2.0.0 |
| `validTextStyle` | `TextStyle?` | `null` | 2.0.0 |
| `invalidTextStyle` | `TextStyle?` | `null` | 2.0.0 |
| `itemBuilder` | `Widget? Function(PasswordRuleItem)?` | `null` | 2.0.0 |
| `padding` | `EdgeInsetsGeometry?` | `null` | 2.0.0 |
| `margin` | `EdgeInsetsGeometry?` | `null` | 2.0.0 |
| `crossAxisAlignment` | `CrossAxisAlignment` | `start` | 2.0.0 |
| `mainAxisAlignment` | `MainAxisAlignment` | `start` | 2.0.0 |
| `ruleOrder` | `List<PasswordRuleType>?` | `null` | 2.0.0 |
| `unicodeLetters` | `bool` | `false` | 2.2.0 |
| `countGraphemes` | `bool` | `false` | 2.2.0 |
| `useThemeColors` | `bool` | `false` | 2.2.0 |
| `neutralWhenEmpty` | `bool` | `false` | 2.2.0 |
| `neutralColor` | `Color?` | `colorScheme.onSurfaceVariant` | 2.2.0 |
| `animationDuration` | `Duration?` | `null` | 2.2.0 |
| `showProgress` | `bool` | `false` | 2.2.0 |
| `progressBuilder` | `Widget Function(int, int)?` | `null` | 2.2.0 |
| `compactIcons` | `bool` | `false` | 2.2.0 |
| `validAnnouncement` | `String?` | `null` | 2.2.0 |
| `invalidAnnouncement` | `String?` | `null` | 2.2.0 |

Consulte a [referência de API no pub.dev](https://pub.dev/documentation/password_check/latest/)
para a documentação gerada.

## Licença / License

MIT — consulte / see [LICENSE](LICENSE).
