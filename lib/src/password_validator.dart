import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show StringCharacters;

import 'password_rule.dart';

/// Regras de validação de senha sem dependência de widget.
///
/// É a mesma lógica usada por [PasswordChecklist], exposta para reutilização
/// em formulários, por exemplo no `validator` de um `TextFormField`:
///
/// ```dart
/// const validator = PasswordValidator(minCharacters: 10);
///
/// TextFormField(validator: validator.formFieldValidator);
/// ```
///
/// Since 2.2.0
@immutable
class PasswordValidator {
  /// Cria um validador. Os defaults são os mesmos de [PasswordChecklist].
  const PasswordValidator({
    this.checkMinCharacters = true,
    this.checkSpecialCharacter = true,
    this.checkNumber = true,
    this.checkUppercase = true,
    this.checkLowercase = true,
    this.checkOnlyNumbers = false,
    this.minCharacters = 8,
    this.specialCharactersRegex,
    this.unicodeLetters = false,
    this.countGraphemes = false,
  });

  /// Verifica comprimento mínimo.
  final bool checkMinCharacters;

  /// Verifica caractere especial.
  final bool checkSpecialCharacter;

  /// Verifica presença de número.
  final bool checkNumber;

  /// Verifica letra maiúscula.
  final bool checkUppercase;

  /// Verifica letra minúscula.
  final bool checkLowercase;

  /// Rejeita senhas compostas apenas por números.
  final bool checkOnlyNumbers;

  /// Comprimento mínimo quando [checkMinCharacters] é true.
  final int minCharacters;

  /// Regex para caracteres especiais. Se null, usa
  /// [defaultSpecialCharactersRegex].
  final RegExp? specialCharactersRegex;

  /// Reconhece letras acentuadas e de outros alfabetos (como `É`, `ç`, `Ω`)
  /// nas regras de maiúscula e minúscula.
  ///
  /// Default false: apenas `A-Z` e `a-z`, como na linha 2.x.
  ///
  /// Since 2.2.0
  final bool unicodeLetters;

  /// Conta o comprimento por símbolo visível (grapheme cluster) em vez de
  /// unidades UTF-16. Com true, `'😀'` conta como 1 caractere, e não 2.
  ///
  /// Default false: usa `String.length`, como na linha 2.x.
  ///
  /// Since 2.2.0
  final bool countGraphemes;

  /// Regex padrão de caracteres especiais: `!@#$%^&*(),.?":{}|<>`.
  static final RegExp defaultSpecialCharactersRegex = RegExp(
    r'[!@#$%^&*(),.?":{}|<>]',
  );

  /// Regex ampliada: qualquer pontuação ou símbolo Unicode, incluindo
  /// `- _ + = [ ] / \ ; ' ~ ``, `€` e emoji.
  ///
  /// Não é o default, para preservar o comportamento 2.x. Use em
  /// [specialCharactersRegex] ou em [PasswordChecklist.specialCharactersRegex].
  ///
  /// Since 2.2.0
  static final RegExp extendedSpecialCharactersRegex = RegExp(
    r'[\p{P}\p{S}]',
    unicode: true,
  );

  static final RegExp _digit = RegExp(r'\d');
  static final RegExp _upper = RegExp(r'[A-Z]');
  static final RegExp _lower = RegExp(r'[a-z]');
  static final RegExp _onlyDigits = RegExp(r'^\d+$');
  static final RegExp _unicodeUpper = RegExp(r'\p{Lu}', unicode: true);
  static final RegExp _unicodeLower = RegExp(r'\p{Ll}', unicode: true);

  /// Comprimento de [password] conforme [countGraphemes].
  int length(String password) =>
      countGraphemes ? password.characters.length : password.length;

  /// Avalia [password] contra as regras habilitadas.
  PasswordValidationResult validate(String password) {
    final special = specialCharactersRegex ?? defaultSpecialCharactersRegex;
    final upper = unicodeLetters ? _unicodeUpper : _upper;
    final lower = unicodeLetters ? _unicodeLower : _lower;
    return PasswordValidationResult._({
      if (checkMinCharacters)
        PasswordRuleType.minCharacters: length(password) >= minCharacters,
      if (checkSpecialCharacter)
        PasswordRuleType.specialCharacter: special.hasMatch(password),
      if (checkNumber) PasswordRuleType.number: _digit.hasMatch(password),
      if (checkUppercase) PasswordRuleType.uppercase: upper.hasMatch(password),
      if (checkLowercase) PasswordRuleType.lowercase: lower.hasMatch(password),
      if (checkOnlyNumbers)
        PasswordRuleType.notOnlyNumbers:
            password.isEmpty || !_onlyDigits.hasMatch(password),
    });
  }

  /// Validador compatível com `FormField.validator`.
  ///
  /// Retorna a mensagem padrão (pt-BR) da primeira regra não atendida, ou
  /// null quando a senha é válida.
  String? formFieldValidator(String? value) {
    final result = validate(value ?? '');
    if (result.isValid) return null;
    return switch (result.failedRules.first) {
      PasswordRuleType.minCharacters => PasswordChecklistMessages.minCharacters(
        minCharacters,
      ),
      PasswordRuleType.specialCharacter =>
        PasswordChecklistMessages.specialCharacter,
      PasswordRuleType.number => PasswordChecklistMessages.number,
      PasswordRuleType.uppercase => PasswordChecklistMessages.uppercase,
      PasswordRuleType.lowercase => PasswordChecklistMessages.lowercase,
      PasswordRuleType.notOnlyNumbers =>
        PasswordChecklistMessages.notOnlyNumbers,
    };
  }

  @override
  bool operator ==(Object other) =>
      other is PasswordValidator &&
      other.checkMinCharacters == checkMinCharacters &&
      other.checkSpecialCharacter == checkSpecialCharacter &&
      other.checkNumber == checkNumber &&
      other.checkUppercase == checkUppercase &&
      other.checkLowercase == checkLowercase &&
      other.checkOnlyNumbers == checkOnlyNumbers &&
      other.minCharacters == minCharacters &&
      other.unicodeLetters == unicodeLetters &&
      other.countGraphemes == countGraphemes &&
      _sameRegex(other.specialCharactersRegex, specialCharactersRegex);

  @override
  int get hashCode => Object.hash(
    checkMinCharacters,
    checkSpecialCharacter,
    checkNumber,
    checkUppercase,
    checkLowercase,
    checkOnlyNumbers,
    minCharacters,
    unicodeLetters,
    countGraphemes,
    specialCharactersRegex?.pattern,
  );

  static bool _sameRegex(RegExp? previous, RegExp? current) {
    if (identical(previous, current)) return true;
    if (previous == null || current == null) return false;
    return previous.pattern == current.pattern &&
        previous.isCaseSensitive == current.isCaseSensitive &&
        previous.isMultiLine == current.isMultiLine &&
        previous.isDotAll == current.isDotAll &&
        previous.isUnicode == current.isUnicode;
  }
}

/// Resultado de [PasswordValidator.validate].
///
/// Since 2.2.0
@immutable
class PasswordValidationResult {
  const PasswordValidationResult._(this.rules);

  /// Estado de cada regra habilitada (true = atendida), na ordem padrão.
  final Map<PasswordRuleType, bool> rules;

  /// Se todas as regras habilitadas foram atendidas. Sem regras, é true.
  bool get isValid => rules.values.every((satisfied) => satisfied);

  /// Regras habilitadas que não foram atendidas, na ordem padrão.
  List<PasswordRuleType> get failedRules => [
    for (final entry in rules.entries)
      if (!entry.value) entry.key,
  ];

  /// Quantidade de regras atendidas.
  int get satisfiedCount => rules.values.where((v) => v).length;

  /// Estado de [rule], ou null se a regra não estiver habilitada.
  bool? operator [](PasswordRuleType rule) => rules[rule];

  @override
  bool operator ==(Object other) =>
      other is PasswordValidationResult && mapEquals(other.rules, rules);

  @override
  int get hashCode =>
      Object.hashAll(rules.entries.map((e) => (e.key, e.value)));
}
