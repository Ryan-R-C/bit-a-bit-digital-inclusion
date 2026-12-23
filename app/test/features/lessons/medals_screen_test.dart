import 'dart:typed_data';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/presentation/medals_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _historyId = 'historia-da-computacao';
const _internetId = 'historia-da-internet';

/// Two modules with two lessons each, one question per lesson.
final _history = _module(_historyId, ['h1', 'h2']);
final _internet = _module(_internetId, ['i1']);

Module _module(String id, List<String> lessonIds) => Module(
  id: id,
  lessons: [
    for (final lessonId in lessonIds)
      Lesson(
        id: lessonId,
        questions: [
          SingleChoiceQuestion(
            id: '$lessonId-q1',
            type: QuestionType.singleChoiceText,
            options: const [
              ChoiceOption(id: 'a', isCorrect: true),
              ChoiceOption(id: 'b', isCorrect: false),
            ],
            explanation: 'Explicação.',
          ),
        ],
      ),
  ],
);

ModuleContent _content(String id, String title) => ModuleContent(
  id: id,
  title: title,
  description: '',
  lessons: const [],
  glossary: const {},
  images: const {},
);

/// A completed lesson without a perfect score, so only the module medal
/// can be earned by it.
LessonProgress _completed(String moduleId, String lessonId) =>
    LessonProgress(moduleId: moduleId, lessonId: lessonId, completed: true);

class _FakeModules implements ModuleRepository {
  _FakeModules(this.modules);

  final List<Module> modules;

  @override
  Future<List<Module>> downloadedModules() async => modules;

  @override
  Future<Module?> module(String id) async {
    for (final module in modules) {
      if (module.id == id) return module;
    }
    return null;
  }
}

class _FakeContents implements ModuleContentRepository {
  _FakeContents(this.contents);

  final Map<String, ModuleContent> contents;

  @override
  Future<ModuleContent?> content(String moduleId) async => contents[moduleId];

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async => null;
}

class _FakeProgress implements ProgressRepository {
  _FakeProgress(this.progress);

  StudentProgress progress;

  @override
  Future<StudentProgress> load() async => progress;

  @override
  Future<void> save(StudentProgress progress) async => this.progress = progress;
}

class _FakeSyncQueue implements SyncQueue {
  @override
  Future<void> enqueue(StudentProgress progress) async {}

  @override
  Future<StudentProgress?> pending() async => null;

  @override
  Future<void> markSent(StudentProgress sent) async {}
}

Future<void> _pump(
  WidgetTester tester, {
  List<Module> modules = const [],
  Map<String, ModuleContent> contents = const {},
  StudentProgress progress = StudentProgress.empty,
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
        moduleRepositoryProvider.overrideWith(
          (ref) async => _FakeModules(modules),
        ),
        moduleContentRepositoryProvider.overrideWith(
          (ref) async => _FakeContents(contents),
        ),
        progressRepositoryProvider.overrideWith(
          (ref) async => _FakeProgress(progress),
        ),
        syncQueueProvider.overrideWith((ref) async => _FakeSyncQueue()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const MedalsScreen(),
      ),
    ),
  );
  await tester.pump();
  await tester.pumpAndSettle();
}

/// The medal pill whose name is [name].
Finder _medal(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(AppMedal));

void main() {
  testWidgets('shows the title and no medal before a module is downloaded', (
    tester,
  ) async {
    await _pump(tester);

    expect(find.text('Medalhas'), findsOneWidget);
    expect(
      find.text('As medalhas aparecem depois de baixar um módulo.'),
      findsOneWidget,
    );
    expect(find.byType(AppMedal), findsNothing);
  });

  testWidgets('lists one module medal per downloaded module, using the '
      'module title from the content', (tester) async {
    await _pump(
      tester,
      modules: [_history, _internet],
      contents: {
        _historyId: _content(_historyId, 'História da Computação'),
        _internetId: _content(_internetId, 'História da Internet'),
      },
    );

    expect(find.text('Módulo concluído'), findsNWidgets(2));
    expect(find.text('História da Computação'), findsOneWidget);
    expect(find.text('História da Internet'), findsOneWidget);
    expect(find.text('100% numa lição'), findsOneWidget);
    expect(find.text('Narração'), findsOneWidget);
  });

  testWidgets('a module medal is not earned while the module is open', (
    tester,
  ) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
      progress: StudentProgress(lessons: [_completed(_historyId, 'h1')]),
    );

    expect(
      find.descendant(
        of: _medal('Módulo concluído'),
        matching: find.text('A conquistar'),
      ),
      findsOneWidget,
    );
    expect(find.text('Conquistada'), findsNothing);
  });

  testWidgets('a module medal is earned once every lesson is completed', (
    tester,
  ) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
      progress: StudentProgress(
        lessons: [_completed(_historyId, 'h1'), _completed(_historyId, 'h2')],
      ),
    );

    expect(
      find.descendant(
        of: _medal('Módulo concluído'),
        matching: find.text('Conquistada'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the 100% medal is earned with a perfect score in any attempt', (
    tester,
  ) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
      progress: StudentProgress(
        lessons: [
          LessonProgress(
            moduleId: _historyId,
            lessonId: 'h1',
            best: LessonScore(correctCount: 4, questionCount: 4),
          ),
        ],
      ),
    );

    expect(
      find.descendant(
        of: _medal('100% numa lição'),
        matching: find.text('Conquistada'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Chegar a 100% de acertos numa lição, em qualquer tentativa'),
      findsOneWidget,
    );
  });

  testWidgets('the narration medal is earned after a narration is listened '
      'to the end', (tester) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
      progress: StudentProgress(
        lessons: [
          const LessonProgress(
            moduleId: _historyId,
            lessonId: 'h1',
            narrationCompleted: true,
          ),
        ],
      ),
    );

    expect(
      find.descendant(
        of: _medal('Narração'),
        matching: find.text('Conquistada'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Ouvir a narração de uma lição até o fim'),
      findsOneWidget,
    );
  });

  testWidgets('reserves a place for the class goal, with no number and no '
      'student named, until the teacher sets one (RN-32)', (tester) async {
    await _pump(tester);

    expect(find.text('Meta da turma'), findsOneWidget);
    expect(
      find.text(
        'Quando o professor criar uma meta, a barra da turma aparece aqui.',
      ),
      findsOneWidget,
    );
    expect(find.byType(AppProgressBar), findsNothing);
  });

  testWidgets('keeps the class goal above the medals', (tester) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
    );

    expect(
      tester.getTopLeft(find.text('Meta da turma')).dy,
      lessThan(tester.getTopLeft(find.byType(AppMedal).first).dy),
    );
  });

  testWidgets('shows no streak, ranking or countdown (RN-43)', (tester) async {
    await _pump(
      tester,
      modules: [_history],
      contents: {_historyId: _content(_historyId, 'História da Computação')},
    );

    expect(find.textContaining('dias'), findsNothing);
    expect(find.textContaining('sequência'), findsNothing);
    expect(find.textContaining('ranking'), findsNothing);
  });

  testWidgets('shows no module title that is not in the content', (
    tester,
  ) async {
    await _pump(tester, modules: [_history]);

    expect(find.text('Módulo concluído'), findsOneWidget);
    expect(find.text('História da Computação'), findsNothing);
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
      await _pump(
        tester,
        modules: [_history],
        contents: {_historyId: _content(_historyId, 'História da Computação')},
        progress: StudentProgress(lessons: [_completed(_historyId, 'h1')]),
        dark: variant.$2,
        textScale: variant.$3,
      );

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  }
}
