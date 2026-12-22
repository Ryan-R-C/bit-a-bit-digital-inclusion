import 'package:app/app.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lessons/module_test_support.dart';

Finder _semanticsLabel(String label) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == label,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) =>
    _tap(tester, find.text(text));

void main() {
  testWidgets(
    'entry → trail → module → lesson → challenges → end, with no network',
    (tester) async {
      tester.view
        ..physicalSize = const Size(400, 1600)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The module was downloaded before; from here on there is no content
      // origin at all (contentRemoteProvider is null).
      final device = await openDevice(tester, installed: true);
      final progress = MemoryProgress();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localStorageProvider.overrideWith((ref) async => device.storage),
            contentRemoteProvider.overrideWithValue(null),
            progressRepositoryProvider.overrideWith((ref) async => progress),
          ],
          child: const App(),
        ),
      );
      await settle(tester);

      // Entry (RN-02): no tabs before the class code.
      expect(find.text('Trilha'), findsNothing);
      await tester.enterText(
        find.widgetWithText(TextField, 'Código da turma'),
        'abc234',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Seu apelido'),
        'Lua',
      );
      await _tapText(tester, 'Entrar');

      // Trail: the downloaded module, with its title from the content.
      expect(find.text('Trilha'), findsWidgets);
      expect(find.text('Módulo de exemplo'), findsWidgets);
      await _tapText(tester, 'Continuar');

      // Module: the first lesson is open.
      await _tapText(tester, 'Lição de exemplo 1');

      // Lesson: text from the content package.
      expect(
        find.text('Parágrafo de exemplo com um termo de exemplo.'),
        findsOneWidget,
      );
      await _tapText(tester, 'Começar os desafios');

      // Challenges: the three types.
      expect(find.text('Pergunta de exemplo com texto?'), findsOneWidget);
      await _tapText(tester, 'Opção certa de exemplo');
      await _tapText(tester, 'Confirmar');
      await _tapText(tester, 'Próxima');

      await _tap(tester, _semanticsLabel('Quadrado cinza de exemplo.'));
      await _tapText(tester, 'Confirmar');
      await _tapText(tester, 'Próxima');

      for (final word in ['frase', 'de', 'exemplo']) {
        await _tapText(tester, word);
      }
      await _tapText(tester, 'Confirmar');
      await _tapText(tester, 'Ver resultado');

      // End: real result, saved on the device and queued for sync (RN-34).
      expect(find.text('Você acertou 3 de 3'), findsOneWidget);
      final saved = progress.value.lesson('example-module', 'example-lesson-1');
      expect(saved.completed, isTrue);
      expect(saved.best?.correctCount, 3);
      final queued = await tester.runAsync(
        () => LocalSyncQueue(device.storage.db).pending(),
      );
      expect(
        queued?.lesson('example-module', 'example-lesson-1').completed,
        isTrue,
      );

      // Back to the module: the second lesson is now open (RN-27).
      await _tapText(tester, 'Voltar ao módulo');
      expect(find.textContaining('Conclua'), findsNothing);
    },
  );
}
