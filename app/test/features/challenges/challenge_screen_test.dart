import 'package:app/features/challenges/presentation/challenge_screen.dart';
import 'package:app/features/challenges/presentation/lesson_end_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'challenge_fakes.dart';

const screen = ChallengeScreen(moduleId: moduleId, lessonId: lessonId);

Finder semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

/// Answers the three questions right, in order.
Future<void> answerAll(WidgetTester tester, {bool missSecond = false}) async {
  await tapText(tester, 'Resposta A');
  await tapText(tester, 'Confirmar');
  await tapText(tester, 'Próxima');
  await tester.tap(
    semanticsLabel(missSecond ? 'Seta para baixo' : 'Seta para cima'),
  );
  await tester.pumpAndSettle();
  await tapText(tester, 'Confirmar');
  await tapText(tester, 'Próxima');
  for (final word in ['UCLA', 'e', 'SRI']) {
    await tapText(tester, word);
  }
  await tapText(tester, 'Confirmar');
  await tapText(tester, 'Ver resultado');
}

void main() {
  testWidgets('shows the question number and prompt', (tester) async {
    await Harness().pump(tester, screen);

    expect(find.text('Pergunta 1 de 3'), findsOneWidget);
    expect(find.text('Primeira pergunta?'), findsOneWidget);
    expect(find.text('Resposta A'), findsOneWidget);
    expect(find.text('Resposta B'), findsOneWidget);
  });

  testWidgets('RN-18 confirm needs an answer and nothing is revealed first', (
    tester,
  ) async {
    await Harness().pump(tester, screen);

    FilledButton confirm() => tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Confirmar'),
    );
    expect(confirm().onPressed, isNull);

    await tapText(tester, 'Resposta B');

    expect(confirm().onPressed, isNotNull);
    expect(find.text('Certo'), findsNothing);
    expect(find.text('Ainda não'), findsNothing);
    expect(find.text('Explicação um.'), findsNothing);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('the choice can change until it is confirmed', (tester) async {
    await Harness().pump(tester, screen);

    await tapText(tester, 'Resposta B');
    await tapText(tester, 'Resposta A');
    await tapText(tester, 'Confirmar');

    expect(find.text('Explicação um.'), findsOneWidget);
    expect(find.text('Certo'), findsWidgets);
    expect(find.text('Ainda não'), findsNothing);
  });

  testWidgets('RN-19 a miss says "Ainda não" with the right answer and why', (
    tester,
  ) async {
    await Harness().pump(tester, screen);

    await tapText(tester, 'Resposta B');
    await tapText(tester, 'Confirmar');

    // The option and the panel, each with the words, not only color.
    expect(find.text('Ainda não'), findsNWidgets(2));
    expect(find.byIcon(Icons.replay), findsNWidgets(2));
    expect(find.textContaining('Resposta certa: Resposta A'), findsOneWidget);
    expect(find.textContaining('Explicação um.'), findsOneWidget);
    expect(find.textContaining('rrado'), findsNothing);
  });

  testWidgets('RN-18 after confirming the answer cannot change', (
    tester,
  ) async {
    await Harness().pump(tester, screen);

    await tapText(tester, 'Resposta B');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Resposta A');

    expect(find.text('Ainda não'), findsNWidgets(2));
    expect(find.text('Confirmar'), findsNothing);
    expect(find.text('Próxima'), findsOneWidget);
  });

  testWidgets('RN-14 image options read their alternative text', (
    tester,
  ) async {
    await Harness().pump(tester, screen);
    await tapText(tester, 'Resposta A');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');

    expect(find.text('Pergunta 2 de 3'), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));
    final handle = tester.ensureSemantics();
    expect(find.bySemanticsLabel('Seta para cima'), findsOneWidget);
    expect(find.bySemanticsLabel('Seta para baixo'), findsOneWidget);

    await tester.tap(semanticsLabel('Seta para baixo'));
    await tester.pumpAndSettle();
    expect(find.text('Ainda não'), findsNothing);
    await tapText(tester, 'Confirmar');

    expect(find.bySemanticsLabel('Seta para baixo, Ainda não'), findsOneWidget);
    expect(find.bySemanticsLabel('Seta para cima, Certo'), findsOneWidget);
    expect(
      find.textContaining('Resposta certa: Seta para cima'),
      findsOneWidget,
    );
    handle.dispose();
  });

  Future<void> goToBuild(WidgetTester tester) async {
    await tapText(tester, 'Resposta A');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');
    await tester.tap(semanticsLabel('Seta para cima'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');
  }

  testWidgets('RN-16 words are added by tap and removed by tapping again', (
    tester,
  ) async {
    await Harness().pump(tester, screen);
    await goToBuild(tester);

    expect(find.text('Pergunta 3 de 3'), findsOneWidget);
    expect(find.text('Sua resposta aparece aqui.'), findsOneWidget);

    await tapText(tester, 'UCLA');
    await tapText(tester, 'RAND');
    expect(find.text('Sua resposta aparece aqui.'), findsNothing);
    // Each word is in the offered list and in the answer.
    expect(find.text('UCLA'), findsNWidgets(2));

    // The word in the answer is the one with the close icon.
    await tester.tap(
      find.ancestor(
        of: find.byIcon(Icons.close).first,
        matching: find.byType(FilledButton),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('UCLA'), findsOneWidget);
    expect(find.text('RAND'), findsNWidgets(2));
    expect(find.byIcon(Icons.close), findsOneWidget);
  });

  testWidgets('RN-16 the order matters', (tester) async {
    await Harness().pump(tester, screen);
    await goToBuild(tester);

    for (final word in ['SRI', 'e', 'UCLA']) {
      await tapText(tester, word);
    }
    await tapText(tester, 'Confirmar');

    expect(find.text('Ainda não'), findsOneWidget);
    expect(find.textContaining('Resposta certa: UCLA e SRI'), findsOneWidget);
    expect(find.text('Ver resultado'), findsOneWidget);
  });

  testWidgets('RN-16 the right words in order are right', (tester) async {
    await Harness().pump(tester, screen);
    await goToBuild(tester);

    for (final word in ['UCLA', 'e', 'SRI']) {
      await tapText(tester, word);
    }
    await tapText(tester, 'Confirmar');

    expect(find.text('Certo'), findsOneWidget);
    expect(find.text('Explicação três.'), findsOneWidget);
  });

  testWidgets(
    '15-20 the end saves the attempt, queues it and shows the score',
    (tester) async {
      final harness = Harness();
      await harness.pump(tester, screen);

      await answerAll(tester);

      expect(find.byType(LessonEndScreen), findsOneWidget);
      expect(find.text('Você acertou 3 de 3'), findsOneWidget);
      expect(harness.progress.saved, hasLength(1));
      expect(harness.queue.enqueued, hasLength(1));
      final saved = harness.progress.saved.single.lesson(moduleId, lessonId);
      expect(saved.best, LessonScore(correctCount: 3, questionCount: 3));
      expect(saved.completed, isTrue);
      expect(find.text('Lição concluída!'), findsOneWidget);
      // 10 for the lesson and 1 for each right answer.
      expect(find.text('Pontos ganhos: +13'), findsOneWidget);
      // A single lesson: module medal and 100% medal are both new (RN-30).
      expect(
        find.text(AppMedal.nameOf(MedalKind.lessonPerfect)),
        findsOneWidget,
      );
      expect(
        find.text(AppMedal.nameOf(MedalKind.moduleCompleted)),
        findsOneWidget,
      );
    },
  );

  testWidgets('15-19 2 of 3 is the real result and is under 70%', (
    tester,
  ) async {
    final harness = Harness();
    await harness.pump(tester, screen);

    await answerAll(tester, missSecond: true);

    expect(find.text('Você acertou 2 de 3'), findsOneWidget);
    expect(find.text('Quase lá! Tente de novo.'), findsOneWidget);
    expect(find.textContaining('mínimo é 70%'), findsOneWidget);
    expect(find.textContaining('Errar não tira pontos'), findsOneWidget);
    final saved = harness.progress.saved.single.lesson(moduleId, lessonId);
    expect(saved.completed, isFalse);
    expect(find.text('Pontos ganhos: 0'), findsOneWidget);
    expect(find.text(AppMedal.nameOf(MedalKind.lessonPerfect)), findsNothing);
  });

  testWidgets('RN-23 redo starts a fresh attempt', (tester) async {
    await Harness().pump(tester, screen);
    await answerAll(tester);

    await tapText(tester, 'Refazer a lição');

    expect(find.byType(ChallengeScreen), findsOneWidget);
    expect(find.text('Pergunta 1 de 3'), findsOneWidget);
    expect(find.text('Resposta A'), findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      final name = '${dark ? 'dark' : 'light'} x$scale';

      testWidgets('guidelines on the questions, $name', (tester) async {
        final handle = tester.ensureSemantics();
        await Harness().pump(tester, screen, dark: dark, textScale: scale);

        Future<void> check() async {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          expect(tester.takeException(), isNull);
        }

        await check();
        await tapText(tester, 'Resposta B');
        await check();
        await tapText(tester, 'Confirmar');
        await check();
        await tapText(tester, 'Próxima');
        await check();
        await tester.tap(semanticsLabel('Seta para baixo'));
        await tester.pumpAndSettle();
        await tapText(tester, 'Confirmar');
        await check();
        await tapText(tester, 'Próxima');
        await tapText(tester, 'UCLA');
        await check();
        await tapText(tester, 'Confirmar');
        await check();
        handle.dispose();
      });
    }
  }
}
