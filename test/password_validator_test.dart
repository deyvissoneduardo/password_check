import 'package:flutter_test/flutter_test.dart';
import 'package:password_check/password_check.dart';

void main() {
  group('PasswordValidator', () {
    const validator = PasswordValidator();

    test('regras_padrao_na_ordem_padrao', () {
      final result = validator.validate('');
      expect(result.rules.keys, [
        PasswordRuleType.minCharacters,
        PasswordRuleType.specialCharacter,
        PasswordRuleType.number,
        PasswordRuleType.uppercase,
        PasswordRuleType.lowercase,
      ]);
      expect(result.isValid, isFalse);
      expect(result.satisfiedCount, 0);
      expect(result[PasswordRuleType.notOnlyNumbers], isNull);
    });

    test('senha_valida', () {
      final result = validator.validate('Senha123!');
      expect(result.isValid, isTrue);
      expect(result.failedRules, isEmpty);
      expect(result.satisfiedCount, 5);
    });

    test('lista_regras_nao_atendidas', () {
      expect(validator.validate('senha123').failedRules, [
        PasswordRuleType.specialCharacter,
        PasswordRuleType.uppercase,
      ]);
    });

    test('sem_regras_habilitadas_e_valido', () {
      const none = PasswordValidator(
        checkMinCharacters: false,
        checkSpecialCharacter: false,
        checkNumber: false,
        checkUppercase: false,
        checkLowercase: false,
      );
      expect(none.validate('').isValid, isTrue);
      expect(none.validate('').rules, isEmpty);
    });

    test('apenas_numeros', () {
      const onlyNumbers = PasswordValidator(
        checkMinCharacters: false,
        checkSpecialCharacter: false,
        checkNumber: false,
        checkUppercase: false,
        checkLowercase: false,
        checkOnlyNumbers: true,
      );
      expect(onlyNumbers.validate('').isValid, isTrue);
      expect(onlyNumbers.validate('123').isValid, isFalse);
      expect(onlyNumbers.validate('123a').isValid, isTrue);
      expect(onlyNumbers.validate('12 3').isValid, isTrue);
    });

    test('comprimento_minimo_nos_limites', () {
      const min = PasswordValidator(
        checkSpecialCharacter: false,
        checkNumber: false,
        checkUppercase: false,
        checkLowercase: false,
        minCharacters: 3,
      );
      expect(min.validate('ab').isValid, isFalse);
      expect(min.validate('abc').isValid, isTrue);
      expect(min.validate('   ').isValid, isTrue);
      expect(
        const PasswordValidator(minCharacters: 0)
            .validate('')[PasswordRuleType.minCharacters],
        isTrue,
      );
    });

    test('regex_especial_customizada', () {
      final custom = PasswordValidator(specialCharactersRegex: RegExp(r'_'));
      expect(custom.validate('_')[PasswordRuleType.specialCharacter], isTrue);
      expect(custom.validate('!')[PasswordRuleType.specialCharacter], isFalse);
    });

    test('letras_unicode_opt_in', () {
      final ascii = validator.validate('ÉÇÃ çã');
      expect(ascii[PasswordRuleType.uppercase], isFalse);
      expect(ascii[PasswordRuleType.lowercase], isFalse);

      const unicode = PasswordValidator(unicodeLetters: true);
      final result = unicode.validate('ÉÇÃ çã');
      expect(result[PasswordRuleType.uppercase], isTrue);
      expect(result[PasswordRuleType.lowercase], isTrue);
      expect(unicode.validate('Ωω')[PasswordRuleType.uppercase], isTrue);
      expect(unicode.validate('123')[PasswordRuleType.lowercase], isFalse);
    });

    test('emoji_por_grapheme_opt_in', () {
      const legacy = PasswordValidator(minCharacters: 8);
      const graphemes = PasswordValidator(
        minCharacters: 8,
        countGraphemes: true,
      );
      const fourEmojis = '😀😀😀😀';
      const family = '👨‍👩‍👧';

      expect(legacy.length(fourEmojis), 8);
      expect(
        legacy.validate(fourEmojis)[PasswordRuleType.minCharacters],
        isTrue,
      );
      expect(graphemes.length(fourEmojis), 4);
      expect(
        graphemes.validate(fourEmojis)[PasswordRuleType.minCharacters],
        isFalse,
      );
      expect(graphemes.length(family), 1);
      expect(graphemes.length('Ação'), 4);
    });

    test('regex_especial_ampliada', () {
      final extended = PasswordValidator(
        specialCharactersRegex:
            PasswordValidator.extendedSpecialCharactersRegex,
      );
      const missedByDefault = [
        '-',
        '_',
        '+',
        '=',
        '[',
        ']',
        '/',
        r'\',
        ';',
        "'",
        '~',
        '`',
        '€',
        '😀',
      ];
      for (final char in missedByDefault) {
        expect(
          validator.validate(char)[PasswordRuleType.specialCharacter],
          isFalse,
          reason: 'default 2.x: $char',
        );
        expect(
          extended.validate(char)[PasswordRuleType.specialCharacter],
          isTrue,
          reason: 'ampliada: $char',
        );
      }
      for (final char in ['a', 'Z', '1', ' ', 'É', 'ç']) {
        expect(
          extended.validate(char)[PasswordRuleType.specialCharacter],
          isFalse,
          reason: 'não especial: $char',
        );
      }
    });

    test('form_field_validator', () {
      expect(validator.formFieldValidator('Senha123!'), isNull);
      expect(
        validator.formFieldValidator(null),
        PasswordChecklistMessages.minCharacters(8),
      );
      expect(
        validator.formFieldValidator('senha123'),
        PasswordChecklistMessages.specialCharacter,
      );
    });

    test('igualdade', () {
      expect(const PasswordValidator(), const PasswordValidator());
      expect(
        PasswordValidator(specialCharactersRegex: RegExp('_')),
        PasswordValidator(specialCharactersRegex: RegExp('_')),
      );
      expect(
        const PasswordValidator(),
        isNot(const PasswordValidator(minCharacters: 9)),
      );
      expect(validator.validate('a'), validator.validate('b'));
      expect(validator.validate('a'), isNot(validator.validate('A')));
    });
  });
}
