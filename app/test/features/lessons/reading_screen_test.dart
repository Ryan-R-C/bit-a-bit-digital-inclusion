import 'package:app/features/lessons/presentation/reading_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _note =
    'O tamanho do texto acompanha a configuração de fonte do celular. '
    'A leitura simplificada e a narração em áudio chegam numa próxima versão.';

Future<void> _pump(
  WidgetTester tester, {
  bool dark = false,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(400, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: const ReadingScreen(),
    ),
  );
}

void main() {
  testWidgets('shows the title and the note about text size and later '
      'versions, and nothing else', (tester) async {
    await _pump(tester);

    expect(find.text('Leitura'), findsOneWidget);
    expect(find.text(_note), findsOneWidget);
    expect(find.byType(Text), findsNWidgets(2));
  });

  for (final variant in [
    ('light', false, 1.0),
    ('dark', true, 1.0),
    ('light at 200%', false, 2.0),
  ]) {
    testWidgets('meets the accessibility guidelines (${variant.$1})', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, dark: variant.$2, textScale: variant.$3);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }
}
