import 'package:app/features/lessons/presentation/glossary_sheet.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'module_test_support.dart';

const _bit = GlossaryEntry(
  id: 'bit',
  term: 'Bit',
  definition: 'Menor unidade de informação.',
);

/// Enough terms for the list to scroll on a small phone at 200%.
const _entries = [
  _bit,
  GlossaryEntry(id: 'byte', term: 'Byte', definition: 'Oito bits juntos.'),
  GlossaryEntry(
    id: 'algorithm',
    term: 'Algoritmo',
    definition: 'Sequência de passos para resolver um problema.',
  ),
  GlossaryEntry(
    id: 'browser',
    term: 'Navegador',
    definition: 'Programa usado para abrir páginas da internet.',
  ),
];

/// Theme and text size of each run.
const _variants = [
  ('light', false, 1.0),
  ('dark', true, 1.0),
  ('light at 200%', false, 2.0),
];

/// The two ways the sheet opens: one term, or every term of the lesson.
final _sheets = <(String, void Function(BuildContext), String?)>[
  ('one term', (context) => showGlossaryTermSheet(context, _bit), null),
  (
    'the list of terms',
    (context) => showGlossaryListSheet(context, _entries),
    'Glossário',
  ),
];

/// Opens a sheet on a small phone. The text size is set on the device, so
/// that it also reaches the sheet, which is a route outside the home screen.
Future<void> _openSheet(
  WidgetTester tester,
  void Function(BuildContext) open, {
  required bool dark,
  required double textScale,
}) async {
  tester.view
    ..physicalSize = const Size(360, 640)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(
    MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      home: Scaffold(
        body: Builder(
          builder: (context) =>
              AppButton(label: 'Abrir', onPressed: () => open(context)),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Abrir'));
  await tester.pumpAndSettle();
}

void main() {
  for (final (name, dark, textScale) in _variants) {
    for (final (sheet, open, title) in _sheets) {
      testWidgets('glossary sheet with $sheet meets the accessibility '
          'guidelines ($name)', (tester) async {
        final handle = tester.ensureSemantics();
        await _openSheet(tester, open, dark: dark, textScale: textScale);

        final definition = find.text(_bit.definition);
        expect(definition, findsOneWidget);
        expect(
          MediaQuery.textScalerOf(tester.element(definition)).scale(10),
          10 * textScale,
        );
        expect(
          find.text('Glossário'),
          title == null ? findsNothing : findsOneWidget,
        );
        expect(find.widgetWithText(AppButton, 'Fechar'), findsOneWidget);
        if (title != null && textScale > 1) {
          final list = tester.state<ScrollableState>(find.byType(Scrollable));
          expect(list.position.maxScrollExtent, greaterThan(0));
        }
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }
}
