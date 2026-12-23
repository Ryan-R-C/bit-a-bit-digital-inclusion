import 'package:app/features/challenges/presentation/challenge_screen.dart';
import 'package:app/features/challenges/presentation/lesson_end_screen.dart';
import 'package:app/features/lessons/presentation/lesson_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'challenge_fakes.dart';

LessonEndScreen end(int correct, int total) => LessonEndScreen(
  moduleId: moduleId,
  result: AttemptResult(
    lessonId: lessonId,
    score: LessonScore(correctCount: correct, questionCount: total),
  ),
);

const nextLessonId = 'l2';

/// The test module with a second lesson after [lessonId].
Module twoLessonModule() {
  final first = buildModule().lessons.single;
  return Module(
    id: moduleId,
    lessons: [first, Lesson(id: nextLessonId, questions: first.questions)],
  );
}

ModuleContent twoLessonContent() {
  final content = buildContent();
  return ModuleContent(
    id: content.id,
    title: content.title,
    description: content.description,
    lessons: [
      ...content.lessons,
      LessonContent(
        id: nextLessonId,
        title: 'Segunda lição',
        body: const [],
        simplifiedBody: const [],
        questions: const {},
      ),
    ],
    glossary: content.glossary,
    images: content.images,
  );
}

/// Progress as saved after an attempt of [lessonId] with [correct] of 3.
StudentProgress progressAfter(int correct) => StudentProgress(
  lessons: [
    LessonProgress(
      moduleId: moduleId,
      lessonId: lessonId,
      best: LessonScore(correctCount: correct, questionCount: 3),
      completed: correct * 100 / 3 >= rules.passingPercent,
    ),
  ],
);

/// A harness of the two-lesson module, with the attempt already saved.
Harness twoLessonHarness(int correct) {
  final harness = Harness(
    module: twoLessonModule(),
    content: twoLessonContent(),
  );
  harness.progress.saved.add(progressAfter(correct));
  return harness;
}

/// A page with one button, [label], that opens [next] over it.
Widget opener(String label, WidgetBuilder next) => Builder(
  builder: (context) => Scaffold(
    body: TextButton(
      onPressed: () {
        Navigator.of(context).push(MaterialPageRoute<void>(builder: next));
      },
      child: Text(label),
    ),
  ),
);

final nextButton = find.widgetWithText(AppButton, 'Próxima lição');

void main() {
  testWidgets('RN-22 7 of 10 completes the lesson', (tester) async {
    await Harness().pump(tester, end(7, 10));

    expect(find.text('Você acertou 7 de 10'), findsOneWidget);
    expect(find.text('Lição concluída!'), findsOneWidget);
    expect(find.textContaining('mínimo de 70%'), findsOneWidget);
  });

  testWidgets('RN-22 4 of 6 does not complete it, and the tone is kind', (
    tester,
  ) async {
    await Harness().pump(tester, end(4, 6));

    expect(find.text('Você acertou 4 de 6'), findsOneWidget);
    expect(find.text('Lição concluída!'), findsNothing);
    expect(find.text('Quase lá! Tente de novo.'), findsOneWidget);
    expect(find.textContaining('Errar não tira pontos'), findsOneWidget);
  });

  testWidgets('RN-22 5 of 6 completes it', (tester) async {
    await Harness().pump(tester, end(5, 6));

    expect(find.text('Lição concluída!'), findsOneWidget);
  });

  testWidgets('RN-23 offers to redo, also after completing', (tester) async {
    await Harness().pump(tester, end(3, 3));

    await tester.tap(find.text('Refazer a lição'));
    await tester.pumpAndSettle();

    expect(find.byType(ChallengeScreen), findsOneWidget);
  });

  testWidgets('goes back to the screen under the lesson', (tester) async {
    final harness = Harness();
    await harness.pump(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => end(1, 3))),
            child: const Text('abrir'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.byType(LessonEndScreen), findsOneWidget);

    await tester.tap(find.text('Voltar ao módulo'));
    await tester.pumpAndSettle();

    expect(find.byType(LessonEndScreen), findsNothing);
    expect(find.text('abrir'), findsOneWidget);
  });

  testWidgets('RN-27 offers the next lesson once it is unlocked', (
    tester,
  ) async {
    await twoLessonHarness(3).pump(tester, end(3, 3));

    expect(nextButton, findsOneWidget);
    expect(
      tester.widget<AppButton>(nextButton).variant,
      AppButtonVariant.filled,
    );
    expect(find.text('Refazer a lição'), findsOneWidget);
    expect(find.text('Voltar ao módulo'), findsOneWidget);
  });

  testWidgets('the next lesson replaces the lesson, over the module', (
    tester,
  ) async {
    final harness = twoLessonHarness(3);
    await harness.pump(
      tester,
      opener('módulo', (_) => opener('lição atual', (_) => end(3, 3))),
    );
    await tester.tap(find.text('módulo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('lição atual'));
    await tester.pumpAndSettle();

    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.byType(LessonEndScreen), findsNothing);
    expect(
      tester.widget<LessonScreen>(find.byType(LessonScreen)).lessonId,
      nextLessonId,
    );
    expect(find.text('Segunda lição'), findsWidgets);

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();

    expect(find.byType(LessonScreen), findsNothing);
    expect(find.text('lição atual'), findsNothing);
    expect(find.text('módulo'), findsOneWidget);
  });

  testWidgets('RN-27 no next lesson while the lesson is not passed', (
    tester,
  ) async {
    await twoLessonHarness(1).pump(tester, end(1, 3));

    expect(find.text('Quase lá! Tente de novo.'), findsOneWidget);
    expect(nextButton, findsNothing);
    final redo = find.widgetWithText(AppButton, 'Refazer a lição');
    expect(tester.widget<AppButton>(redo).variant, AppButtonVariant.filled);
  });

  testWidgets('no next lesson after the last lesson of the module', (
    tester,
  ) async {
    final harness = Harness();
    harness.progress.saved.add(progressAfter(3));
    await harness.pump(tester, end(3, 3));

    expect(find.text('Lição concluída!'), findsOneWidget);
    expect(nextButton, findsNothing);
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('guidelines, ${dark ? 'dark' : 'light'} x$scale', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await Harness().pump(tester, end(2, 3), dark: dark, textScale: scale);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      final mode = dark ? 'dark' : 'light';
      testWidgets('guidelines with the next lesson, $mode x$scale', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final harness = twoLessonHarness(3);
        await harness.pump(tester, end(3, 3), dark: dark, textScale: scale);

        expect(nextButton, findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }
}
