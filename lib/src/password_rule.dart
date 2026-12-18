/// Identificadores das regras de validação de senha.
///
/// Usado para [PasswordChecklist.ruleOrder] e [PasswordChecklist.customIconBuilder].
///
/// Since 2.0.0
enum PasswordRuleType {
  /// Comprimento mínimo de caracteres.
  minCharacters,

  /// Presença de caractere especial.
  specialCharacter,

  /// Presença de número.
  number,

  /// Presença de letra maiúscula.
  uppercase,

  /// Presença de letra minúscula.
  lowercase,

  /// Senha não pode ser apenas números.
  notOnlyNumbers,
}

/// Mensagens padrão em português (pt-BR).
///
/// Since 2.0.0
class PasswordChecklistMessages {
  const PasswordChecklistMessages._();

  /// Mensagem para comprimento mínimo.
  static String minCharacters(int min) =>
      'Deve conter pelo menos $min caracteres';

  /// Mensagem para caractere especial.
  static const String specialCharacter = 'Deve conter um caractere especial';

  /// Mensagem para número.
  static const String number = 'Deve conter um número';

  /// Mensagem para maiúscula.
  static const String uppercase = 'Deve conter uma letra maiúscula';

  /// Mensagem para minúscula.
  static const String lowercase = 'Deve conter uma letra minúscula';

  /// Mensagem para não apenas números.
  static const String notOnlyNumbers = 'Não deve conter apenas números';

  /// Texto do indicador de progresso. Since 2.2.0
  static String progress(int satisfied, int total) =>
      '$satisfied de $total requisitos atendidos';
}

/// Mensagens prontas em inglês (en).
///
/// Passe-as nos parâmetros de mensagem do [PasswordChecklist], por exemplo
/// `numberMessage: PasswordChecklistEnglishMessages.number`.
///
/// Since 2.2.0
class PasswordChecklistEnglishMessages {
  const PasswordChecklistEnglishMessages._();

  /// Mensagem para comprimento mínimo.
  static String minCharacters(int min) => 'Must be at least $min characters';

  /// Mensagem para caractere especial.
  static const String specialCharacter = 'Must contain a special character';

  /// Mensagem para número.
  static const String number = 'Must contain a number';

  /// Mensagem para maiúscula.
  static const String uppercase = 'Must contain an uppercase letter';

  /// Mensagem para minúscula.
  static const String lowercase = 'Must contain a lowercase letter';

  /// Mensagem para não apenas números.
  static const String notOnlyNumbers = 'Must not contain only numbers';

  /// Texto do indicador de progresso. Since 2.2.0
  static String progress(int satisfied, int total) =>
      '$satisfied of $total requirements met';
}
