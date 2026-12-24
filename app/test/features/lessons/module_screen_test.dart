import 'package:app/features/lessons/presentation/lesson_screen.dart';
import 'package:app/features/lessons/presentation/module_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'module_test_support.dart';

void main() {
  Future<void> pump(
    WidgetTester tester, {
    StudentProgress progress = StudentProgress.empty,
    bool dark = false,
    double textScale = 1,
  }) async {
    final device = await openDevice(tester, installed: true);
    await pumpScreen(
      tester,
      const ModuleScreen(moduleId: 'example-module'),
      device.overrides(progress: MemoryProgress(progress)),
      dark: dark,
      textScale: textScale,
    );
  }

  testWidgets('shows title and description from the content', (tester) async {
    await pump(tester);

    expect(find.text('Módulo de exemplo'), findsOneWidget);
    expect(find.text('Descrição de exemplo do módulo.'), findsOneWidget);
    expect(find.textContaining('0 de 2 lições concluídas'), findsOneWidget);
  });

  testWidgets('RN-27 the second lesson is blocked and says why', (
    tester,
  ) async {
    await pump(tester);

    expect(find.text('Lição de exemplo 1'), findsOneWidget);
    expect(
      find.textContaining('Próxima lição · toque para começar'),
      findsOneWidget,
    );
    expect(find.text('Bloqueada: conclua a lição anterior'), findsOneWidget);
    expect(
      find.textContaining('Conclua "Lição de exemplo 1" para abrir'),
      findsOneWidget,
    );

    await tester.tap(find.textContaining('Lição de exemplo 2'));
    await settle(tester);
    expect(find.byType(LessonScreen), findsNothing);
  });

  testWidgets('a done lesson shows the best result and can be redone '
      '(RN-23), and the next one opens', (tester) async {
    await pump(tester, progress: progressWithLesson1(correct: 1));

    expect(find.text('Concluída'), findsOneWidget);
    expect(
      find.textContaining('Melhor resultado: 1 de 2 acertos'),
      findsOneWidget,
    );
    expect(find.textContaining('Toque para refazer'), findsOneWidget);
    expect(find.textContaining('Próxima lição'), findsOneWidget);
    expect(find.textContaining('Bloqueada'), findsNothing);

    await tester.tap(find.textContaining('Melhor resultado'));
    await settle(tester);
    final screen = tester.widget<LessonScreen>(find.byType(LessonScreen));
    expect(screen.moduleId, 'example-module');
    expect(screen.lessonId, 'example-lesson-1');
  });

  testWidgets('tapping the next lesson opens it', (tester) async {
    await pump(tester, progress: progressWithLesson1());

    await tester.tap(find.textContaining('Lição de exemplo 2'));
    await settle(tester);
    expect(
      tester.widget<LessonScreen>(find.byType(LessonScreen)).lessonId,
      'example-lesson-2',
    );
  });

  testWidgets('a module that is not downloaded says so', (tester) async {
    final device = await openDevice(tester);
    await pumpScreen(
      tester,
      const ModuleScreen(moduleId: 'example-module'),
      device.overrides(),
    );

    expect(find.textContaining('não está baixado'), findsOneWidget);
  });

  testWidgets('state words are read by screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, progress: progressWithLesson1());

    expect(
      find.bySemanticsLabel(
        RegExp('Lição de exemplo 1.*Concluída', dotAll: true),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  group('guidelines', () {
    for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 2.0)]) {
      for (final done in [false, true]) {
        testWidgets('dark: $dark, text x$scale, lesson 1 done: $done', (
          tester,
        ) async {
          await pump(
            tester,
            progress: done ? progressWithLesson1() : StudentProgress.empty,
            dark: dark,
            textScale: scale,
          );
          await expectAccessible(tester);
          expect(tester.takeException(), isNull);
          expect(find.byType(AppLessonCard), findsNWidgets(2));
        });
      }

      for (final (name, broken, message) in [
        ('not downloaded', false, 'não está baixado'),
        ('cannot be opened', true, 'Não foi possível abrir este módulo'),
      ]) {
        testWidgets('dark: $dark, text x$scale, module $name', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester, installed: broken);
          await pumpScreen(
            tester,
            const ModuleScreen(moduleId: 'example-module'),
            device.overrides(progress: broken ? BrokenProgress() : null),
            dark: dark,
            textScale: scale,
          );

          expect(find.textContaining(message), findsOneWidget);
          await expectAccessible(tester);
          expect(tester.takeException(), isNull);
          handle.dispose();
        });
      }
    }
  });
}
