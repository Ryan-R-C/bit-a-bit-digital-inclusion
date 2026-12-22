import 'dart:convert';
import 'dart:typed_data';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const moduleId = 'm1';
const lessonId = 'l1';

const rules = GameRules(
  passingPercent: 70,
  pointsPerCompletedLesson: 10,
  pointsPerCorrectAnswer: 1,
  pointsPerLevel: 50,
);

/// A 1x1 transparent PNG.
final pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
  'hKmMIQAAAABJRU5ErkJggg==',
);

/// text, image and build questions of one lesson of one module.
Module buildModule() => Module(
  id: moduleId,
  lessons: [
    Lesson(
      id: lessonId,
      questions: [
        SingleChoiceQuestion(
          id: 'q1',
          type: QuestionType.singleChoiceText,
          options: const [
            ChoiceOption(id: 'a', isCorrect: true),
            ChoiceOption(id: 'b', isCorrect: false),
          ],
          explanation: 'Explicação um.',
        ),
        SingleChoiceQuestion(
          id: 'q2',
          type: QuestionType.singleChoiceImage,
          options: const [
            ChoiceOption(id: 'up', isCorrect: true),
            ChoiceOption(id: 'down', isCorrect: false),
          ],
          explanation: 'Explicação dois.',
        ),
        BuildAnswerQuestion(
          id: 'q3',
          words: const ['UCLA', 'e', 'SRI', 'RAND'],
          answer: const ['UCLA', 'e', 'SRI'],
          explanation: 'Explicação três.',
        ),
      ],
    ),
  ],
);

ModuleContent buildContent() => ModuleContent(
  id: moduleId,
  title: 'Módulo de teste',
  description: 'Descrição',
  lessons: [
    LessonContent(
      id: lessonId,
      title: 'Lição de teste',
      body: const [],
      simplifiedBody: const [],
      questions: {
        'q1': QuestionContent(
          id: 'q1',
          prompt: 'Primeira pergunta?',
          optionTexts: const {'a': 'Resposta A', 'b': 'Resposta B'},
        ),
        'q2': QuestionContent(
          id: 'q2',
          prompt: 'Qual seta vem depois?',
          optionImageIds: const {'up': 'i-up', 'down': 'i-down'},
        ),
        'q3': QuestionContent(id: 'q3', prompt: 'Monte a resposta.'),
      },
    ),
  ],
  glossary: const {},
  images: const {
    'i-up': ContentImage(
      id: 'i-up',
      file: 'media/up.png',
      alt: 'Seta para cima',
      credit: 'c',
      license: 'l',
    ),
    'i-down': ContentImage(
      id: 'i-down',
      file: 'media/down.png',
      alt: 'Seta para baixo',
      credit: 'c',
      license: 'l',
    ),
  },
);

class FakeModules implements ModuleRepository {
  FakeModules(this._module);

  final Module _module;

  @override
  Future<List<Module>> downloadedModules() async => [_module];

  @override
  Future<Module?> module(String id) async => id == _module.id ? _module : null;
}

class FakeContent implements ModuleContentRepository {
  FakeContent(this._content);

  final ModuleContent _content;

  @override
  Future<ModuleContent?> content(String id) async =>
      id == _content.id ? _content : null;

  @override
  Future<Uint8List?> imageBytes(String module, String imageId) async =>
      pngBytes;
}

class FakeProgress implements ProgressRepository {
  final saved = <StudentProgress>[];

  @override
  Future<StudentProgress> load() async =>
      saved.isEmpty ? StudentProgress.empty : saved.last;

  @override
  Future<void> save(StudentProgress progress) async => saved.add(progress);
}

class FakeQueue implements SyncQueue {
  final enqueued = <StudentProgress>[];

  @override
  Future<void> enqueue(StudentProgress progress) async =>
      enqueued.add(progress);

  @override
  Future<StudentProgress?> pending() async => null;

  @override
  Future<void> markSent(StudentProgress sent) async {}
}

class Harness {
  Harness({Module? module, ModuleContent? content})
    : modules = FakeModules(module ?? buildModule()),
      contents = FakeContent(content ?? buildContent());

  final FakeModules modules;
  final FakeContent contents;
  final progress = FakeProgress();
  final queue = FakeQueue();

  List<Override> get overrides => [
    moduleRepositoryProvider.overrideWith((ref) async => modules),
    moduleContentRepositoryProvider.overrideWith((ref) async => contents),
    progressRepositoryProvider.overrideWith((ref) async => progress),
    syncQueueProvider.overrideWith((ref) async => queue),
    gameRulesProvider.overrideWith((ref) async => rules),
  ];

  Future<void> pump(
    WidgetTester tester,
    Widget home, {
    bool dark = false,
    double textScale = 1,
  }) async {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          builder: (context, child) => MediaQuery.withClampedTextScaling(
            minScaleFactor: textScale,
            maxScaleFactor: textScale,
            child: child!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }
}
