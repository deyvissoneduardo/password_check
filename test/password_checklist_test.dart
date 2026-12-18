import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:password_check/password_check.dart';

void main() {
  group('PasswordChecklist', () {
    late TextEditingController controller;

    setUp(() {
      controller = TextEditingController();
    });

    tearDown(() {
      controller.dispose();
    });

    Future<void> pumpChecklist(
      WidgetTester tester, {
      ValueChanged<bool>? onValidationChanged,
      bool checkEightCharacters = true,
      bool checkSpecialCharacter = true,
      bool checkNumber = true,
      bool checkUppercase = true,
      bool checkLowercase = true,
      bool checkOnlyNumbers = false,
      int minCharacters = 8,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (v) => onValidationChanged?.call(v),
              checkEightCharacters: checkEightCharacters,
              checkSpecialCharacter: checkSpecialCharacter,
              checkNumber: checkNumber,
              checkUppercase: checkUppercase,
              checkLowercase: checkLowercase,
              checkOnlyNumbers: checkOnlyNumbers,
              minCharacters: minCharacters,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('exibe 5 itens com regras padrão', (tester) async {
      await pumpChecklist(tester);
      expect(find.byType(Checkbox), findsNWidgets(5));
    });

    testWidgets('exibe 6 itens quando checkOnlyNumbers é true', (tester) async {
      await pumpChecklist(tester, checkOnlyNumbers: true);
      expect(find.byType(Checkbox), findsNWidgets(6));
    });

    testWidgets('onValidationChanged recebe false para senha vazia', (
      tester,
    ) async {
      bool? received;
      await pumpChecklist(tester, onValidationChanged: (v) => received = v);
      expect(received, isFalse);
    });

    testWidgets('onValidationChanged recebe true para senha válida', (
      tester,
    ) async {
      bool? received;
      await pumpChecklist(tester, onValidationChanged: (v) => received = v);
      controller.text = 'Senha123!';
      await tester.pump();
      expect(received, isTrue);
    });

    testWidgets('valida comprimento mínimo', (tester) async {
      await pumpChecklist(tester, minCharacters: 6);
      controller.text = 'Ab1!';
      await tester.pump();
      expect(find.text('Deve conter pelo menos 6 caracteres'), findsOneWidget);

      controller.text = 'Abc12!';
      await tester.pump();
      expect(find.text('Deve conter pelo menos 6 caracteres'), findsOneWidget);
    });

    testWidgets('valida caractere especial', (tester) async {
      await pumpChecklist(tester);
      controller.text = 'Senha123';
      await tester.pump();
      expect(find.text('Deve conter um caractere especial'), findsOneWidget);

      controller.text = 'Senha123!';
      await tester.pump();
      expect(find.text('Deve conter um caractere especial'), findsOneWidget);
    });

    testWidgets('valida número', (tester) async {
      await pumpChecklist(tester);
      controller.text = 'Senha!';
      await tester.pump();
      expect(find.text('Deve conter um número'), findsOneWidget);

      controller.text = 'Senha1!';
      await tester.pump();
      expect(find.text('Deve conter um número'), findsOneWidget);
    });

    testWidgets('valida maiúscula e minúscula', (tester) async {
      await pumpChecklist(tester);
      controller.text = 'senha123!';
      await tester.pump();
      expect(find.text('Deve conter uma letra maiúscula'), findsOneWidget);

      controller.text = 'SENHA123!';
      await tester.pump();
      expect(find.text('Deve conter uma letra minúscula'), findsOneWidget);
    });

    testWidgets('checkOnlyNumbers rejeita senha apenas números', (
      tester,
    ) async {
      bool? received;
      await pumpChecklist(
        tester,
        checkOnlyNumbers: true,
        checkEightCharacters: false,
        checkSpecialCharacter: false,
        checkNumber: false,
        checkUppercase: false,
        checkLowercase: false,
        onValidationChanged: (v) => received = v,
      );

      controller.text = '123456';
      await tester.pump();
      expect(received, isFalse);
      expect(find.text('Não deve conter apenas números'), findsOneWidget);

      controller.text = '123a';
      await tester.pump();
      expect(received, isTrue);
    });

    testWidgets('respeita mensagens customizadas', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              eightCharactersMessage: 'Min 8 chars',
              specialCharacterMessage: 'Need special',
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Min 8 chars'), findsOneWidget);
      expect(find.text('Need special'), findsOneWidget);
    });

    testWidgets('respeita specialCharactersRegex customizado', (tester) async {
      bool? isValid;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (v) => isValid = v,
              specialCharactersRegex: RegExp(r'[@]'),
              checkEightCharacters: false,
              checkNumber: false,
              checkUppercase: false,
              checkLowercase: false,
            ),
          ),
        ),
      );
      await tester.pump();

      controller.text = '!';
      await tester.pump();
      expect(isValid, isFalse);

      controller.text = '@';
      await tester.pump();
      expect(isValid, isTrue);
    });

    testWidgets('ruleOrder altera ordem dos itens', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              ruleOrder: const [
                PasswordRuleType.uppercase,
                PasswordRuleType.lowercase,
                PasswordRuleType.minCharacters,
                PasswordRuleType.number,
                PasswordRuleType.specialCharacter,
              ],
            ),
          ),
        ),
      );
      await tester.pump();

      final rows = tester.widgetList<Row>(find.byType(Row));
      expect(rows.length, greaterThanOrEqualTo(5));
    });

    testWidgets('itemBuilder substitui layout padrão', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              itemBuilder: (item) =>
                  ListTile(title: Text('Custom: ${item.message}')),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(ListTile), findsNWidgets(5));
      expect(find.byType(Checkbox), findsNothing);
    });

    testWidgets('remove listener no dispose', (tester) async {
      await pumpChecklist(tester);
      addTearDown(() {
        controller.text = 'x';
      });
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('preserva_api_publica_2x', (tester) async {
      final oldController = controller;
      final newController = TextEditingController(text: '@');
      addTearDown(newController.dispose);
      final events = <bool>[];
      var activeController = oldController;
      var minCharacters = 8;
      var specialCharactersRegex = RegExp(r'[!]');
      var builtItems = 0;
      late StateSetter rebuild;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return PasswordChecklist(
                  controller: activeController,
                  onValidationChanged: events.add,
                  checkEightCharacters: true,
                  checkSpecialCharacter: true,
                  checkNumber: false,
                  checkUppercase: false,
                  checkLowercase: false,
                  checkOnlyNumbers: false,
                  minCharacters: minCharacters,
                  specialCharactersRegex: specialCharactersRegex,
                  validColor: Colors.blue,
                  invalidColor: Colors.orange,
                  eightCharactersMessage: 'Comprimento público',
                  specialCharacterMessage: 'Regex público',
                  customIconBuilder: (ruleId, isValid) => Icon(
                    isValid ? Icons.check : Icons.close,
                    key: ValueKey('$ruleId-$isValid'),
                  ),
                  itemSpacing: 4,
                  validTextStyle: const TextStyle(fontWeight: FontWeight.w600),
                  invalidTextStyle: const TextStyle(
                    fontWeight: FontWeight.w300,
                  ),
                  padding: const EdgeInsets.all(2),
                  margin: const EdgeInsets.all(3),
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  ruleOrder: const [
                    PasswordRuleType.specialCharacter,
                    PasswordRuleType.minCharacters,
                  ],
                  itemBuilder: (PasswordRuleItem item) {
                    builtItems++;
                    return Row(
                      children: [
                        Text(item.ruleId),
                        Text('${item.isValid}'),
                        Text(item.message),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      );

      expect(events, [false]);
      expect(find.text(PasswordRuleType.specialCharacter.name), findsOneWidget);
      expect(find.text('true'), findsNothing);

      rebuild(() {
        activeController = newController;
      });
      await tester.pump();

      expect(events, [false]);
      expect(find.text('true'), findsNothing);

      rebuild(() {
        minCharacters = 1;
        specialCharactersRegex = RegExp(r'[@]');
      });
      await tester.pump();

      expect(events, [false, true]);
      expect(find.text('true'), findsNWidgets(2));

      final builtItemsAfterReconfiguration = builtItems;
      oldController.text = 'Senha123!';
      await tester.pump();
      expect(events, [false, true]);
      expect(find.text('true'), findsNWidgets(2));
      expect(builtItems, builtItemsAfterReconfiguration);

      newController.text = 'x';
      await tester.pump();
      expect(events, [false, true, false]);
      expect(find.text('true'), findsOneWidget);
    });

    testWidgets('atualiza_regra_sem_callback_redundante', (tester) async {
      controller.text = 'senha';
      final events = <bool>[];

      await pumpChecklist(tester, onValidationChanged: events.add);
      Checkbox numberCheckbox() => tester.widget<Checkbox>(
        find.descendant(
          of: find.widgetWithText(Row, PasswordChecklistMessages.number),
          matching: find.byType(Checkbox),
        ),
      );

      expect(events, [false]);
      expect(numberCheckbox().value, isFalse);

      controller.text = 'senha1';
      await tester.pump();

      expect(numberCheckbox().value, isTrue);
      expect(events, [false]);
    });

    testWidgets('emite_inicial_e_transicoes_globais', (tester) async {
      final events = <bool>[];
      await pumpChecklist(tester, onValidationChanged: events.add);

      expect(events, [false]);

      controller.text = 'senha1';
      await tester.pump();
      expect(events, [false]);

      controller.text = 'Senha123!';
      await tester.pump();
      expect(events, [false, true]);

      controller.text = 'Senha123!x';
      await tester.pump();
      expect(events, [false, true]);

      controller.text = 'senha123!';
      await tester.pump();
      expect(events, [false, true, false]);
    });

    testWidgets('permite_setState_no_callback', (tester) async {
      controller.text = 'Senha123!';
      final host = GlobalKey<_SetStateHostState>();

      await tester.pumpWidget(_SetStateHost(key: host, controller: controller));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('valid=true'), findsOneWidget);

      host.currentState!.setMinCharacters(20);
      await tester.pump();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.text('valid=false'), findsOneWidget);
    });

    testWidgets('nao_reconstroi_sem_mudanca_de_regra', (tester) async {
      var builds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkSpecialCharacter: false,
              checkNumber: false,
              checkUppercase: false,
              checkEightCharacters: false,
              itemBuilder: (item) {
                builds++;
                return Text('${item.ruleId}:${item.isValid}');
              },
            ),
          ),
        ),
      );
      expect(builds, 1);

      controller.text = 'a';
      await tester.pump();
      expect(builds, 2);
      expect(find.text('lowercase:true'), findsOneWidget);

      controller.text = 'ab';
      await tester.pump();
      controller.text = 'abc';
      await tester.pump();
      expect(builds, 2);

      controller.text = '';
      await tester.pump();
      expect(builds, 3);
      expect(find.text('lowercase:false'), findsOneWidget);
    });

    testWidgets('reordena_quando_ruleOrder_muda', (tester) async {
      final order = [PasswordRuleType.number, PasswordRuleType.uppercase];
      Future<void> pump(List<PasswordRuleType> ruleOrder) {
        return tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: PasswordChecklist(
                controller: controller,
                onValidationChanged: (_) {},
                checkEightCharacters: false,
                checkSpecialCharacter: false,
                checkLowercase: false,
                ruleOrder: ruleOrder,
              ),
            ),
          ),
        );
      }

      double y(String text) => tester.getTopLeft(find.text(text)).dy;

      await pump(order);
      expect(
        y(PasswordChecklistMessages.number),
        lessThan(y(PasswordChecklistMessages.uppercase)),
      );

      await pump(order.reversed.toList());
      expect(
        y(PasswordChecklistMessages.uppercase),
        lessThan(y(PasswordChecklistMessages.number)),
      );

      order.setAll(0, [PasswordRuleType.number, PasswordRuleType.uppercase]);
      await pump(order);
      expect(
        y(PasswordChecklistMessages.number),
        lessThan(y(PasswordChecklistMessages.uppercase)),
      );
    });

    testWidgets('unicodeLetters_reconhece_acentos', (tester) async {
      controller.text = 'ÉÇÃ';
      final events = <bool>[];
      Future<void> pump({required bool unicode}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: events.add,
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkNumber: false,
              checkLowercase: false,
              unicodeLetters: unicode,
            ),
          ),
        ),
      );

      await pump(unicode: false);
      await pump(unicode: true);
      await tester.pump();
      expect(events, [false, true]);
    });

    testWidgets('mensagens_em_ingles', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkOnlyNumbers: true,
              minCharacters: 10,
              eightCharactersMessage:
                  PasswordChecklistEnglishMessages.minCharacters(10),
              specialCharacterMessage:
                  PasswordChecklistEnglishMessages.specialCharacter,
              numberMessage: PasswordChecklistEnglishMessages.number,
              uppercaseMessage: PasswordChecklistEnglishMessages.uppercase,
              lowercaseMessage: PasswordChecklistEnglishMessages.lowercase,
              onlyNumbersMessage:
                  PasswordChecklistEnglishMessages.notOnlyNumbers,
            ),
          ),
        ),
      );

      for (final message in [
        'Must be at least 10 characters',
        'Must contain a special character',
        'Must contain a number',
        'Must contain an uppercase letter',
        'Must contain a lowercase letter',
        'Must not contain only numbers',
      ]) {
        expect(find.text(message), findsOneWidget);
      }
    });

    testWidgets('anuncia_mudanca_de_validade', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              validAnnouncement: 'Senha válida',
              invalidAnnouncement: 'Senha inválida',
            ),
          ),
        ),
      );
      expect(tester.takeAnnouncements(), isEmpty);

      controller.text = 'Senha';
      await tester.pump();
      expect(tester.takeAnnouncements(), isEmpty);

      controller.text = 'Senha123!';
      await tester.pump();
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Senha válida',
      ]);

      controller.text = 'Senha123';
      await tester.pump();
      expect(tester.takeAnnouncements().map((a) => a.message), [
        'Senha inválida',
      ]);
    });

    testWidgets('nao_anuncia_por_padrao', (tester) async {
      await pumpChecklist(tester);
      controller.text = 'Senha123!';
      await tester.pump();
      expect(tester.takeAnnouncements(), isEmpty);
    });

    testWidgets('useThemeColors_usa_colorScheme', (tester) async {
      controller.text = 'senha1';
      final semantics = tester.ensureSemantics();

      for (final brightness in Brightness.values) {
        final scheme = ColorScheme.fromSeed(
          seedColor: Colors.purple,
          brightness: brightness,
        );
        await tester.pumpWidget(
          MaterialApp(
            themeAnimationDuration: Duration.zero,
            theme: ThemeData(colorScheme: scheme),
            home: Scaffold(
              body: PasswordChecklist(
                controller: controller,
                onValidationChanged: (_) {},
                checkEightCharacters: false,
                checkSpecialCharacter: false,
                checkLowercase: false,
                useThemeColors: true,
              ),
            ),
          ),
        );

        expect(
          tester
              .widget<Text>(find.text(PasswordChecklistMessages.number))
              .style
              ?.color,
          scheme.primary,
        );
        expect(
          tester
              .widget<Text>(find.text(PasswordChecklistMessages.uppercase))
              .style
              ?.color,
          scheme.error,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      semantics.dispose();
    });

    testWidgets('cores_explicitas_prevalecem_sobre_tema', (tester) async {
      controller.text = 'senha1';
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkLowercase: false,
              useThemeColors: true,
              validColor: Colors.blue,
              invalidColor: Colors.orange,
            ),
          ),
        ),
      );
      expect(
        tester
            .widget<Text>(find.text(PasswordChecklistMessages.number))
            .style
            ?.color,
        Colors.blue,
      );
      expect(
        tester
            .widget<Text>(find.text(PasswordChecklistMessages.uppercase))
            .style
            ?.color,
        Colors.orange,
      );
    });

    testWidgets('neutralWhenEmpty_so_com_campo_vazio', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkUppercase: false,
              checkLowercase: false,
              neutralWhenEmpty: true,
              neutralColor: Colors.grey,
            ),
          ),
        ),
      );
      Color? color() => tester
          .widget<Text>(find.text(PasswordChecklistMessages.number))
          .style
          ?.color;

      expect(color(), Colors.grey);

      controller.text = ' ';
      await tester.pump();
      expect(color(), Colors.red);

      controller.text = '1';
      await tester.pump();
      expect(color(), Colors.green);

      controller.text = '';
      await tester.pump();
      expect(color(), Colors.grey);
    });

    testWidgets('neutralColor_padrao_vem_do_tema', (tester) async {
      final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(colorScheme: scheme),
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              neutralWhenEmpty: true,
            ),
          ),
        ),
      );
      expect(
        tester
            .widget<Text>(find.text(PasswordChecklistMessages.number))
            .style
            ?.color,
        scheme.onSurfaceVariant,
      );
    });

    group('animationDuration', () {
      Future<void> pumpAnimated(
        WidgetTester tester, {
        bool disableAnimations = false,
      }) {
        return tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: MediaQueryData(disableAnimations: disableAnimations),
              child: Scaffold(
                body: PasswordChecklist(
                  controller: controller,
                  onValidationChanged: (_) {},
                  checkEightCharacters: false,
                  checkSpecialCharacter: false,
                  checkUppercase: false,
                  checkLowercase: false,
                  animationDuration: const Duration(milliseconds: 200),
                ),
              ),
            ),
          ),
        );
      }

      Color? textColor(WidgetTester tester) => tester
          .widget<RichText>(
            find.descendant(
              of: find.text(PasswordChecklistMessages.number),
              matching: find.byType(RichText),
            ),
          )
          .text
          .style
          ?.color;

      testWidgets('anima_transicao', (tester) async {
        await pumpAnimated(tester);
        expect(textColor(tester), Colors.red);

        controller.text = '1';
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byType(Checkbox), findsNWidgets(2));
        expect(textColor(tester), isNot(Colors.green));

        await tester.pumpAndSettle();
        expect(find.byType(Checkbox), findsOneWidget);
        expect(textColor(tester), Colors.green);
      });

      testWidgets('respeita_disableAnimations', (tester) async {
        await pumpAnimated(tester, disableAnimations: true);

        controller.text = '1';
        await tester.pump();
        expect(find.byType(Checkbox), findsOneWidget);
        expect(textColor(tester), Colors.green);
      });
    });

    testWidgets('showProgress_exibe_contagem', (tester) async {
      Future<void> pump({
        Widget Function(int, int)? builder,
        bool show = true,
      }) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              showProgress: show,
              progressBuilder: builder,
            ),
          ),
        ),
      );

      await pump(show: false);
      expect(find.textContaining('requisitos atendidos'), findsNothing);

      await pump();
      expect(find.text('0 de 5 requisitos atendidos'), findsOneWidget);

      controller.text = 'senha1';
      await tester.pump();
      expect(find.text('2 de 5 requisitos atendidos'), findsOneWidget);

      await pump(builder: (s, t) => Text('$s/$t'));
      expect(find.text('2/5'), findsOneWidget);
      expect(
        PasswordChecklistEnglishMessages.progress(2, 5),
        '2 of 5 requirements met',
      );
    });

    testWidgets('compactIcons_troca_checkbox_por_icone', (tester) async {
      controller.text = 'senha1';
      Future<void> pump({required bool compact}) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkLowercase: false,
              compactIcons: compact,
            ),
          ),
        ),
      );

      await pump(compact: false);
      final regularHeight = tester
          .getSize(find.byType(PasswordChecklist))
          .height;

      await pump(compact: true);
      expect(find.byType(Checkbox), findsNothing);
      final valid = tester.widget<Icon>(find.byIcon(Icons.check_circle));
      final invalid = tester.widget<Icon>(find.byIcon(Icons.cancel));
      expect(valid.color, Colors.green);
      expect(invalid.color, Colors.red);
      expect(
        tester.getSize(find.byType(PasswordChecklist)).height,
        lessThan(regularHeight),
      );
    });

    testWidgets('colar_senha_emite_uma_vez', (tester) async {
      final events = <bool>[];
      await pumpChecklist(tester, onValidationChanged: events.add);

      controller.text = 'Senha123!';
      await tester.pump();
      controller.text = '';
      await tester.pump();

      expect(events, [false, true, false]);
      expect(find.byType(Checkbox), findsNWidgets(5));
    });

    testWidgets('troca_de_controller_revalida', (tester) async {
      final other = TextEditingController(text: 'Senha123!');
      addTearDown(other.dispose);
      final events = <bool>[];
      Future<void> pump(TextEditingController c) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: c,
              onValidationChanged: events.add,
            ),
          ),
        ),
      );

      await pump(controller);
      await pump(other);
      await tester.pump();
      expect(events, [false, true]);

      controller.text = 'abc';
      await tester.pump();
      expect(events, [false, true]);

      other.text = 'x';
      await tester.pump();
      expect(events, [false, true, false]);
    });

    testWidgets('espacos_e_emoji_no_widget', (tester) async {
      controller.text = '       😀';
      await pumpChecklist(tester);
      final checkbox = tester.widget<Checkbox>(
        find.descendant(
          of: find.widgetWithText(
            Row,
            PasswordChecklistMessages.minCharacters(8),
          ),
          matching: find.byType(Checkbox),
        ),
      );
      expect(checkbox.value, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('preserva_defaults_2x_em_qualquer_tema', (tester) async {
      controller.text = 'senha1';

      for (final brightness in Brightness.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(
              brightness: brightness,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.purple,
                brightness: brightness,
              ),
            ),
            home: Scaffold(
              body: PasswordChecklist(
                controller: controller,
                onValidationChanged: (_) {},
                checkEightCharacters: false,
                checkSpecialCharacter: false,
                checkNumber: true,
                checkUppercase: true,
                checkLowercase: false,
              ),
            ),
          ),
        );

        final validText = tester.widget<Text>(
          find.text(PasswordChecklistMessages.number),
        );
        final invalidText = tester.widget<Text>(
          find.text(PasswordChecklistMessages.uppercase),
        );
        final checkboxes = tester.widgetList<Checkbox>(find.byType(Checkbox));

        expect(validText.style?.color, Colors.green);
        expect(validText.style?.fontWeight, FontWeight.bold);
        expect(invalidText.style?.color, Colors.red);
        expect(invalidText.style?.fontWeight, isNull);
        expect(checkboxes.map((checkbox) => checkbox.side), [
          const BorderSide(color: Colors.green),
          const BorderSide(color: Colors.red),
        ]);
      }
    });

    testWidgets('personalizacoes_prevalecem', (tester) async {
      controller.text = '1';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkNumber: true,
              checkUppercase: true,
              checkLowercase: false,
              validColor: Colors.blue,
              invalidColor: Colors.orange,
              validTextStyle: const TextStyle(
                color: Colors.indigo,
                fontStyle: FontStyle.italic,
              ),
              invalidTextStyle: const TextStyle(
                color: Colors.brown,
                decoration: TextDecoration.underline,
              ),
              customIcon: const Icon(Icons.star, key: ValueKey('fallback')),
              customIconBuilder: (ruleId, isValid) =>
                  ruleId == PasswordRuleType.number.name
                  ? const Icon(Icons.bolt, key: ValueKey('builder'))
                  : null,
            ),
          ),
        ),
      );

      final validText = tester.widget<Text>(
        find.text(PasswordChecklistMessages.number),
      );
      final invalidText = tester.widget<Text>(
        find.text(PasswordChecklistMessages.uppercase),
      );
      expect(
        validText.style,
        const TextStyle(color: Colors.indigo, fontStyle: FontStyle.italic),
      );
      expect(
        invalidText.style,
        const TextStyle(
          color: Colors.brown,
          decoration: TextDecoration.underline,
        ),
      );
      expect(find.byKey(const ValueKey('builder')), findsOneWidget);
      expect(find.byKey(const ValueKey('fallback')), findsOneWidget);
      expect(find.byType(Checkbox), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkNumber: true,
              checkUppercase: false,
              checkLowercase: false,
              customIcon: const Icon(Icons.star, key: ValueKey('ignored')),
              customIconBuilder: (_, _) =>
                  const Icon(Icons.bolt, key: ValueKey('also-ignored')),
              itemBuilder: (item) => Text(
                'Custom: ${item.ruleId}:${item.isValid}:${item.message}',
                key: const ValueKey('custom-item'),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const ValueKey('custom-item')), findsOneWidget);
      expect(find.byKey(const ValueKey('ignored')), findsNothing);
      expect(find.byKey(const ValueKey('also-ignored')), findsNothing);
      expect(find.byType(Checkbox), findsNothing);
    });

    testWidgets('suporta_texto_ampliado', (tester) async {
      // SUT_IS_CORRECT_BECAUSE: o contrato restringe a largura a 320 px,
      // sem impor uma altura que corte verticalmente as seis mensagens.
      tester.view.physicalSize = const Size(320, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const messages = [
        'Deve conter pelo menos oito caracteres para continuar',
        'Deve conter um caractere especial para continuar',
        'Deve conter um número para continuar',
        'Deve conter uma letra maiúscula para continuar',
        'Deve conter uma letra minúscula para continuar',
        'Não deve conter apenas números para continuar',
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: Scaffold(
              body: PasswordChecklist(
                controller: controller,
                onValidationChanged: (_) {},
                checkOnlyNumbers: true,
                eightCharactersMessage: messages[0],
                specialCharacterMessage: messages[1],
                numberMessage: messages[2],
                uppercaseMessage: messages[3],
                lowercaseMessage: messages[4],
                onlyNumbersMessage: messages[5],
              ),
            ),
          ),
        ),
      );

      for (final message in messages) {
        expect(find.text(message), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('expoe_item_semantico_unificado', (tester) async {
      final semantics = tester.ensureSemantics();
      controller.text = 'senha1';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkNumber: true,
              checkUppercase: true,
              checkLowercase: false,
            ),
          ),
        ),
      );

      final numberNode = tester.getSemantics(
        find.bySemanticsLabel(PasswordChecklistMessages.number),
      );
      final uppercaseNode = tester.getSemantics(
        find.bySemanticsLabel(PasswordChecklistMessages.uppercase),
      );
      expect(
        numberNode,
        matchesSemantics(
          label: PasswordChecklistMessages.number,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      expect(
        uppercaseNode,
        matchesSemantics(
          label: PasswordChecklistMessages.uppercase,
          hasCheckedState: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('icone_customizado_expoe_estado', (tester) async {
      final semantics = tester.ensureSemantics();
      controller.text = 'senha1';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: PasswordChecklist(
              controller: controller,
              onValidationChanged: (_) {},
              checkEightCharacters: false,
              checkSpecialCharacter: false,
              checkLowercase: false,
              customIcon: const Icon(Icons.star, semanticLabel: 'estrela'),
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(
          find.bySemanticsLabel(PasswordChecklistMessages.number),
        ),
        matchesSemantics(
          label: PasswordChecklistMessages.number,
          hasCheckedState: true,
          isChecked: true,
        ),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(PasswordChecklistMessages.uppercase),
        ),
        matchesSemantics(
          label: PasswordChecklistMessages.uppercase,
          hasCheckedState: true,
        ),
      );
      semantics.dispose();
    });
  });
}

class _SetStateHost extends StatefulWidget {
  const _SetStateHost({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<_SetStateHost> createState() => _SetStateHostState();
}

class _SetStateHostState extends State<_SetStateHost> {
  bool valid = false;
  int minCharacters = 8;

  void setMinCharacters(int value) => setState(() => minCharacters = value);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            Text('valid=$valid'),
            PasswordChecklist(
              controller: widget.controller,
              minCharacters: minCharacters,
              onValidationChanged: (v) => setState(() => valid = v),
            ),
          ],
        ),
      ),
    );
  }
}
