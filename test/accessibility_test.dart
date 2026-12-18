import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:password_check/password_check.dart';

typedef _Build = PasswordChecklist Function(TextEditingController controller);

void main() {
  // Cada configuração indica se deve atender ao contraste AA. Os defaults
  // 2.x (Colors.green/red) não atendem e são preservados pela ADR-0001;
  // useThemeColors é a alternativa acessível.
  final configurations = <String, ({bool meetsContrast, _Build build})>{
    'padrão': (
      meetsContrast: false,
      build: (c) => PasswordChecklist(
        controller: c,
        onValidationChanged: (_) {},
        checkOnlyNumbers: true,
      ),
    ),
    'compacto e tema': (
      meetsContrast: true,
      build: (c) => PasswordChecklist(
        controller: c,
        onValidationChanged: (_) {},
        checkOnlyNumbers: true,
        compactIcons: true,
        useThemeColors: true,
        showProgress: true,
      ),
    ),
  };

  for (final MapEntry(key: name, value: config) in configurations.entries) {
    testWidgets('atende_diretrizes_de_acessibilidade ($name)', (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = TextEditingController(text: 'senha1');
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: config.build(controller))),
      );

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      final contrast = await textContrastGuideline.evaluate(tester);
      expect(contrast.passed, config.meetsContrast, reason: contrast.reason);

      // Nenhum item é exposto como controle tocável ou desativado.
      final data = tester
          .getSemantics(find.bySemanticsLabel(PasswordChecklistMessages.number))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isEnabled, Tristate.none);
      semantics.dispose();
    });
  }
}
