import 'dart:typed_data';

import 'package:app/features/challenges/presentation/challenge_screen.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/presentation/lesson_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A valid 1x1 PNG.
final Uint8List _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00, 0x00, 0x00, 0x0d, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, //
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1f, 0x15, 0xc4, 0x89, 0x00, 0x00, 0x00, //
  0x0d, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9c, 0x63, 0xf8, 0xcf, 0xc0, 0xf0, //
  0x1f, 0x00, 0x05, 0x00, 0x01, 0xff, 0x89, 0x99, 0x3d, 0x1d, 0x00, 0x00, //
  0x00, 0x00, 0x49, 0x45, 0x4e, 0x44, 0xae, 0x42, 0x60, 0x82, //
]);

class _FakeRepository implements ModuleContentRepository {
  _FakeRepository({this.withImageBytes = true});

  final bool withImageBytes;

  @override
  Future<ModuleContent?> content(String moduleId) async {
    if (moduleId != 'm1') return null;
    return ModuleContent(
      id: 'm1',
      title: 'Módulo de teste',
      description: 'Descrição',
      lessons: [
        LessonContent(
          id: 'l1',
          title: 'Primeira lição',
          body: const [
            ParagraphBlock(
              text: 'Primeiro parágrafo da lição.',
              glossaryIds: ['bit'],
            ),
            ImageBlock('img1'),
            ParagraphBlock(text: 'Segundo parágrafo, sem termos.'),
          ],
          simplifiedBody: const [],
          questions: const {},
        ),
      ],
      glossary: const {
        'bit': GlossaryEntry(
          id: 'bit',
          term: 'Bit',
          definition: 'Menor unidade de informação.',
        ),
      },
      images: const {
        'img1': ContentImage(
          id: 'img1',
          file: 'media/img1.png',
          alt: 'Um pixel de teste',
          credit: 'Autora Teste',
          license: 'CC BY-SA 4.0',
        ),
      },
    );
  }

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async =>
      withImageBytes ? _png : null;
}

Widget _app({
  required Widget home,
  ModuleContentRepository? repository,
  ThemeData? theme,
  double scale = 1,
}) {
  return ProviderScope(
    overrides: [
      moduleContentRepositoryProvider.overrideWith(
        (ref) async => repository ?? _FakeRepository(),
      ),
    ],
    child: MaterialApp(
      theme: theme ?? AppTheme.light(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: home,
    ),
  );
}

const _lesson = LessonScreen(moduleId: 'm1', lessonId: 'l1');

void main() {
  testWidgets('shows loading indicator, then title, text and credit', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: _lesson));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();

    expect(find.text('Primeira lição'), findsOneWidget);
    expect(find.text('Módulo de teste'), findsOneWidget);
    expect(find.text('Primeiro parágrafo da lição.'), findsOneWidget);
    expect(find.text('Segundo parágrafo, sem termos.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('Autora Teste — CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('image has the alt text as semantic label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Image>(find.byType(Image)).semanticLabel,
      'Um pixel de teste',
    );
    expect(
      tester.getSemantics(find.byType(Image)),
      matchesSemantics(label: 'Um pixel de teste', isImage: true),
    );
    handle.dispose();
  });

  testWidgets('missing image shows the alt text in a box', (tester) async {
    await tester.pumpWidget(
      _app(home: _lesson, repository: _FakeRepository(withImageBytes: false)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Image), findsNothing);
    expect(find.textContaining('Um pixel de teste'), findsOneWidget);
    expect(find.text('Autora Teste — CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('term button opens and closes the glossary sheet', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Bit').first);
    await tester.pumpAndSettle();
    expect(find.text('Menor unidade de informação.'), findsOneWidget);
    expect(find.text('Fechar'), findsOneWidget);

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Menor unidade de informação.'), findsNothing);
  });

  testWidgets('top Glossário button lists the lesson terms', (tester) async {
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(AppButton, 'Glossário'));
    await tester.pumpAndSettle();
    expect(find.text('Menor unidade de informação.'), findsOneWidget);

    await tester.tap(find.text('Fechar'));
    await tester.pumpAndSettle();
    expect(find.text('Menor unidade de informação.'), findsNothing);
  });

  testWidgets('"Começar os desafios" opens the challenge screen', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();

    final button = find.widgetWithText(AppButton, 'Começar os desafios');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final screen = tester.widget<ChallengeScreen>(find.byType(ChallengeScreen));
    expect(screen.moduleId, 'm1');
    expect(screen.lessonId, 'l1');
  });

  for (final (name, home) in [
    ('unknown lesson', const LessonScreen(moduleId: 'm1', lessonId: 'zz')),
    ('unknown module', const LessonScreen(moduleId: 'zz', lessonId: 'l1')),
  ]) {
    testWidgets('$name shows a message and a back button', (tester) async {
      await tester.pumpWidget(
        _app(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(MaterialPageRoute<void>(builder: (_) => home)),
                child: const Text('abrir'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('abrir'));
      await tester.pumpAndSettle();
      expect(find.text('Não encontramos esta lição.'), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, 'Voltar'));
      await tester.pumpAndSettle();
      expect(find.text('abrir'), findsOneWidget);
    });
  }

  for (final (name, theme, scale) in [
    ('light', AppTheme.light(), 1.0),
    ('dark', AppTheme.dark(), 1.0),
    ('200%', AppTheme.light(), 2.0),
  ]) {
    testWidgets('meets accessibility guidelines ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(home: _lesson, theme: theme, scale: scale));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }
}
