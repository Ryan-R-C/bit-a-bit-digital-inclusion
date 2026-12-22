import 'package:app/features/challenges/presentation/challenge_screen.dart';
import 'package:app/features/challenges/presentation/lesson_end_screen.dart';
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
    }
  }
}
