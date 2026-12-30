@Tags(['golden'])
library;

import 'package:app/features/challenges/presentation/challenge_screen.dart';
import 'package:app/features/challenges/presentation/lesson_end_screen.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/classroom/presentation/session.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/presentation/lesson_screen.dart';
import 'package:app/features/lessons/presentation/medals_screen.dart';
import 'package:app/features/lessons/presentation/module_screen.dart';
import 'package:app/features/lessons/presentation/reading_screen.dart';
import 'package:app/features/lessons/presentation/trail_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../features/challenges/challenge_fakes.dart';
import '../features/lessons/module_test_support.dart' as device;
import '../support/empty_device.dart';
import 'golden_support.dart';

/// The main student screens. At 200% the screen is twice as tall, to show the
/// whole page (see `golden_support.dart`). The accessibility guidelines run in
/// each screen's own test, with the Ahem font (see `flutter_test_config.dart`
/// here).
///
/// Update with `flutter test --update-goldens test/golden` and look at the
/// images before committing.
void main() {
  final screens = <String, Future<void> Function(WidgetTester, Variant)>{
    'enter_class': (tester, variant) =>
        pumpGolden(tester, const EnterClassScreen(), [
          studentStoreProvider.overrideWith((ref) async => _NoStudent()),
          ...emptyDeviceOverrides(),
        ], variant),
    'enter_class_left': (tester, variant) =>
        pumpGolden(tester, const EnterClassScreen(), [
          studentStoreProvider.overrideWith((ref) async => _NoStudent()),
          removedFromClassProvider.overrideWithBuild((ref, notifier) => true),
          ...emptyDeviceOverrides(),
        ], variant),
    'trail': (tester, variant) async {
      final phone = await device.openDevice(tester, installed: true);
      await pumpGolden(
        tester,
        const TrailScreen(),
        phone.overrides(
          progress: device.MemoryProgress(device.progressWithLesson1()),
        ),
        variant,
      );
    },
    'module': (tester, variant) async {
      final phone = await device.openDevice(tester, installed: true);
      await pumpGolden(
        tester,
        const ModuleScreen(moduleId: 'example-module'),
        phone.overrides(
          progress: device.MemoryProgress(device.progressWithLesson1()),
        ),
        variant,
      );
    },
    'lesson_with_narration': (tester, variant) => pumpGolden(
      tester,
      const LessonScreen(moduleId: moduleId, lessonId: lessonId),
      [
        ..._harness().overrides,
        narrationRepositoryProvider.overrideWith(
          (ref) async => _OneNarration(),
        ),
      ],
      variant,
    ),
    'challenge_not_yet': (tester, variant) async {
      await pumpGolden(
        tester,
        const ChallengeScreen(moduleId: moduleId, lessonId: lessonId),
        _harness().overrides,
        variant,
      );
      await _tap(tester, 'Teclado e mouse');
      await _tap(tester, 'Confirmar');
      await tester.ensureVisible(find.byType(AppFeedbackPanel));
      await tester.pumpAndSettle();
    },
    'lesson_end': (tester, variant) => pumpGolden(
      tester,
      LessonEndScreen(
        moduleId: moduleId,
        result: AttemptResult(
          lessonId: lessonId,
          score: LessonScore(correctCount: 2, questionCount: 2),
        ),
      ),
      (_harness()..progress.saved.add(_lessonDone)).overrides,
      variant,
    ),
    'medals': (tester, variant) => pumpGolden(
      tester,
      const MedalsScreen(),
      (_harness()..progress.saved.add(_lessonDone)).overrides,
      variant,
    ),
    'reading': (tester, variant) =>
        pumpGolden(tester, const ReadingScreen(), const [], variant),
  };

  runGoldens(screens);
}

const _explanation =
    'O monitor mostra a imagem: é um dispositivo de saída. Teclado e mouse '
    'levam informação para dentro do computador.';

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// One lesson with text of a real lesson's length, a glossary term,
/// narration and two questions, so lines wrap as they do on the phone.
Harness _harness() => Harness(
  module: Module(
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
            explanation: _explanation,
          ),
          SingleChoiceQuestion(
            id: 'q2',
            type: QuestionType.singleChoiceText,
            options: const [
              ChoiceOption(id: 'a', isCorrect: true),
              ChoiceOption(id: 'b', isCorrect: false),
            ],
            explanation: 'Explicação da segunda pergunta.',
          ),
        ],
      ),
      Lesson(
        id: 'l2',
        questions: [
          SingleChoiceQuestion(
            id: 'q1',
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
  ),
  content: ModuleContent(
    id: moduleId,
    title: 'Arquitetura de Computadores',
    description: 'Do que um computador é feito e como as partes conversam.',
    lessons: [
      LessonContent(
        id: lessonId,
        title: 'Entrada, processamento e saída',
        body: const [
          ParagraphBlock(
            text:
                'Todo computador recebe informação, trabalha com ela e '
                'devolve um resultado. Este parágrafo tem o tamanho de um '
                'parágrafo de lição, para mostrar como as linhas quebram.',
            glossaryIds: ['hardware'],
          ),
          ParagraphBlock(
            text:
                'Um segundo parágrafo, mais curto, fecha o texto antes dos '
                'desafios.',
          ),
        ],
        simplifiedBody: const [],
        questions: {
          'q1': QuestionContent(
            id: 'q1',
            prompt: 'Qual destes é um dispositivo de saída?',
            optionTexts: const {'a': 'Monitor', 'b': 'Teclado e mouse'},
          ),
          'q2': QuestionContent(
            id: 'q2',
            prompt: 'Segunda pergunta?',
            optionTexts: const {'a': 'Sim', 'b': 'Não'},
          ),
        },
        audio: const LessonAudio(
          file: 'media/l1.opus',
          duration: Duration(minutes: 3, seconds: 20),
        ),
      ),
      LessonContent(
        id: 'l2',
        title: 'Memória e armazenamento',
        body: const [],
        simplifiedBody: const [],
        questions: const {},
      ),
    ],
    glossary: const {
      'hardware': GlossaryEntry(
        id: 'hardware',
        term: 'Hardware',
        definition: 'A parte física do computador.',
      ),
    },
    images: const {},
  ),
);

/// The lesson done with every answer right, as saved after the attempt.
final _lessonDone = StudentProgress(
  lessons: [
    LessonProgress(
      moduleId: moduleId,
      lessonId: lessonId,
      best: LessonScore(correctCount: 2, questionCount: 2),
      completed: true,
    ),
  ],
);

final class _OneNarration implements NarrationRepository {
  @override
  Future<String?> narrationKey(String module, String lesson) async =>
      module == moduleId && lesson == lessonId ? 'm1/1/media/l1.opus' : null;
}

final class _NoStudent implements StudentStore {
  @override
  Future<Student?> load() async => null;

  @override
  Future<void> save(Student student) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}
