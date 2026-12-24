import 'dart:async';
import 'dart:typed_data';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/presentation/lesson_screen.dart';
import 'package:app/features/lessons/presentation/reading_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _note =
    'O tamanho do texto acompanha a configuração de fonte do celular. '
    'Para ouvir uma lição, toque em "Ouvir narração", no começo dela.';

/// One lesson with a normal and a simplified text.
class _FakeRepository implements ModuleContentRepository {
  @override
  Future<ModuleContent?> content(String moduleId) async => ModuleContent(
    id: 'm1',
    title: 'Módulo de teste',
    description: 'Descrição',
    lessons: [
      LessonContent(
        id: 'l1',
        title: 'Lição de teste',
        body: const [ParagraphBlock(text: 'Texto normal da lição.')],
        simplifiedBody: const [ParagraphBlock(text: 'Texto curto.')],
        questions: const {},
      ),
    ],
    glossary: const {},
    images: const {},
  );

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async => null;
}

Finder get _switch =>
    find.widgetWithText(SwitchListTile, 'Leitura simplificada');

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
    ProviderScope(
      overrides: [
        moduleContentRepositoryProvider.overrideWith(
          (ref) async => _FakeRepository(),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ReadingScreen(),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the title, the simplified reading switch and the note '
      'about text size and narration', (tester) async {
    await _pump(tester);

    expect(find.text('Leitura'), findsOneWidget);
    expect(_switch, findsOneWidget);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(find.text(_note), findsOneWidget);
    expect(find.textContaining('leitura simplificada'), findsNothing);
  });

  testWidgets('turning the switch on makes lessons open in simplified text', (
    tester,
  ) async {
    await _pump(tester);

    await tester.tap(_switch);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(_switch).value, isTrue);

    const lesson = LessonScreen(moduleId: 'm1', lessonId: 'l1');
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => lesson)));
    await tester.pumpAndSettle();
    expect(find.text('Texto curto.'), findsOneWidget);
    expect(find.text('Texto normal da lição.'), findsNothing);
    expect(tester.widget<SwitchListTile>(_switch).value, isTrue);

    await tester.tap(_switch);
    await tester.pumpAndSettle();
    navigator.pop();
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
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
