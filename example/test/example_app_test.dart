import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('habilita_continuar_com_senha_valida', (tester) async {
    await tester.pumpWidget(const PasswordCheckerExampleApp());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Preencha os requisitos'), findsOneWidget);
    FilledButton button() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button().onPressed, isNull);

    await tester.enterText(find.byType(TextField).first, 'Senha1!');
    await tester.pump();

    expect(find.text('Continuar'), findsOneWidget);
    expect(button().onPressed, isNotNull);
  });

  testWidgets('exibe_exemplo_avancado', (tester) async {
    await tester.pumpWidget(const PasswordCheckerExampleApp());
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(
      find.text('Exemplo com itemBuilder e customIconBuilder'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
