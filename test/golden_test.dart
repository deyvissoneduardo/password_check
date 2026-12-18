import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:password_check/password_check.dart';

// A renderização de fontes varia entre sistemas operacionais. As imagens de
// referência foram geradas no macOS e só são comparadas nele; para
// regenerar: `flutter test --update-goldens test/golden_test.dart`.
final bool _skipGoldens = !Platform.isMacOS;

void main() {
  Future<void> pumpGolden(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(400, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: RepaintBoundary(
            key: const ValueKey('golden'),
            child: Padding(padding: const EdgeInsets.all(16), child: child),
          ),
        ),
      ),
    );
  }

  testWidgets('defaults_2x', (tester) async {
    final controller = TextEditingController(text: 'senha1');
    addTearDown(controller.dispose);
    await pumpGolden(
      tester,
      PasswordChecklist(
        controller: controller,
        onValidationChanged: (_) {},
        checkOnlyNumbers: true,
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('golden')),
      matchesGoldenFile('goldens/defaults_2x.png'),
    );
  }, skip: _skipGoldens);

  testWidgets('opcoes_acessiveis', (tester) async {
    final controller = TextEditingController(text: 'senha1');
    addTearDown(controller.dispose);
    await pumpGolden(
      tester,
      PasswordChecklist(
        controller: controller,
        onValidationChanged: (_) {},
        checkOnlyNumbers: true,
        compactIcons: true,
        useThemeColors: true,
        showProgress: true,
      ),
    );
    await expectLater(
      find.byKey(const ValueKey('golden')),
      matchesGoldenFile('goldens/opcoes_acessiveis.png'),
    );
  }, skip: _skipGoldens);
}
