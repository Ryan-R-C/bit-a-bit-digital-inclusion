import 'dart:async';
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

class _FakeNarrations implements NarrationRepository {
  @override
  Future<String?> narrationKey(String moduleId, String lessonId) async =>
      lessonId == 'l3' ? 'm1/1/media/l3.mp3' : null;
}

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
        LessonContent(
          id: 'l2',
          title: 'Lição com leitura simplificada',
          body: const [
            ParagraphBlock(
              text: 'Texto normal, com frases longas e detalhadas.',
              glossaryIds: ['bit'],
            ),
          ],
          simplifiedBody: const [
            ParagraphBlock(text: 'Texto curto.', glossaryIds: ['byte']),
          ],
          questions: const {},
        ),
        LessonContent(
          id: 'l3',
          title: 'Lição com narração',
          body: const [ParagraphBlock(text: 'Texto narrado.')],
          simplifiedBody: const [],
          questions: const {},
          audio: const LessonAudio(
            file: 'media/l3.mp3',
            duration: Duration(seconds: 90),
          ),
        ),
      ],
      glossary: const {
        'bit': GlossaryEntry(
          id: 'bit',
          term: 'Bit',
          definition: 'Menor unidade de informação.',
        ),
        'byte': GlossaryEntry(
          id: 'byte',
          term: 'Byte',
          definition: 'Oito bits juntos.',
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
      narrationRepositoryProvider.overrideWith(
        (ref) async => _FakeNarrations(),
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
const _simplifiable = LessonScreen(moduleId: 'm1', lessonId: 'l2');
const _narrated = LessonScreen(moduleId: 'm1', lessonId: 'l3');

const _normalText = 'Texto normal, com frases longas e detalhadas.';
const _simplifiedText = 'Texto curto.';

Finder get _switch =>
    find.widgetWithText(SwitchListTile, 'Leitura simplificada');

Future<void> _toggleSimplified(WidgetTester tester) async {
  await tester.tap(_switch);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester, Widget screen) async {
  final navigator = tester.state<NavigatorState>(find.byType(Navigator));
  unawaited(navigator.push(MaterialPageRoute<void>(builder: (_) => screen)));
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).pop();
  await tester.pumpAndSettle();
}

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

  testWidgets('a lesson with narration offers it under the title (RN-13)', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: _narrated));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppButton, 'Ouvir narração'), findsOneWidget);
    expect(find.text('0:00 de 1:30'), findsOneWidget);
  });

  testWidgets('a lesson without narration has no player', (tester) async {
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();

    expect(find.text('Ouvir narração'), findsNothing);
  });

  testWidgets('no simplified reading switch when the lesson has no '
      'simplified text', (tester) async {
    await tester.pumpWidget(_app(home: _lesson));
    await tester.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Leitura simplificada'), findsNothing);
  });

  testWidgets('simplified reading switch starts off with the normal text', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: _simplifiable));
    await tester.pumpAndSettle();

    expect(_switch, findsOneWidget);
    expect(find.text('Frases mais curtas'), findsOneWidget);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(find.text(_normalText), findsOneWidget);
    expect(find.text(_simplifiedText), findsNothing);
  });

  testWidgets('turning the switch on shows only the simplified text, and '
      'off brings the normal text back', (tester) async {
    await tester.pumpWidget(_app(home: _simplifiable));
    await tester.pumpAndSettle();

    await _toggleSimplified(tester);
    expect(tester.widget<SwitchListTile>(_switch).value, isTrue);
    expect(find.text(_simplifiedText), findsOneWidget);
    expect(find.text(_normalText), findsNothing);

    await _toggleSimplified(tester);
    expect(tester.widget<SwitchListTile>(_switch).value, isFalse);
    expect(find.text(_normalText), findsOneWidget);
    expect(find.text(_simplifiedText), findsNothing);
  });

  testWidgets('the switch announces its label and state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_app(home: _simplifiable));
    await tester.pumpAndSettle();

    final semantics = tester.getSemantics(_switch);
    expect(semantics.label, contains('Leitura simplificada'));
    expect(semantics, isSemantics(hasToggledState: true, isToggled: false));
    expect(tester.getSize(_switch).height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('glossary terms follow the text that is shown', (tester) async {
    await tester.pumpWidget(_app(home: _simplifiable));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(AppButton, 'Bit'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Byte'), findsNothing);

    await _toggleSimplified(tester);
    expect(find.widgetWithText(AppButton, 'Byte'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Bit'), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, 'Glossário'));
    await tester.pumpAndSettle();
    expect(find.text('Oito bits juntos.'), findsOneWidget);
    expect(find.text('Menor unidade de informação.'), findsNothing);
  });

  testWidgets('the choice is kept when another lesson is opened', (
    tester,
  ) async {
    await tester.pumpWidget(_app(home: const Scaffold(body: Text('início'))));
    await tester.pumpAndSettle();

    await _open(tester, _simplifiable);
    await _toggleSimplified(tester);
    await _back(tester);

    await _open(tester, _lesson);
    expect(find.text('Primeiro parágrafo da lição.'), findsOneWidget);
    await _back(tester);

    await _open(tester, _simplifiable);
    expect(tester.widget<SwitchListTile>(_switch).value, isTrue);
    expect(find.text(_simplifiedText), findsOneWidget);
    expect(find.text(_normalText), findsNothing);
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

    testWidgets('with the narration bar, meets accessibility guidelines '
        '($name)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(home: _narrated, theme: theme, scale: scale),
      );
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Ouvir narração'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('with the simplified reading switch, meets accessibility '
        'guidelines ($name)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(home: _simplifiable, theme: theme, scale: scale),
      );
      await tester.pumpAndSettle();
      expect(_switch, findsOneWidget);
      await _toggleSimplified(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }
}
