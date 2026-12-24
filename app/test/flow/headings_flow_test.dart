import 'package:app/app.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lessons/module_test_support.dart';

/// Labels of the nodes that screen readers list as headings, in order.
List<String> _headings() => find.semantics
    .byPredicate((node) => node.getSemanticsData().flagsCollection.isHeader)
    .evaluate()
    .map((node) => node.label)
    .toList();

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder.first);
  await tester.pump();
  await tester.tap(finder.first);
  await settle(tester);
}

/// Screen readers jump between headings, so each heading must say only its
/// title, not the text that follows it (stage 12).
void main() {
  testWidgets('headings on the trail, lesson, glossary and medals', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final handle = tester.ensureSemantics();
    final device = await openDevice(tester, installed: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWith((ref) async => device.storage),
          contentRemoteProvider.overrideWithValue(null),
          progressRepositoryProvider.overrideWith(
            (ref) async => MemoryProgress(),
          ),
        ],
        child: const App(),
      ),
    );
    await settle(tester);
    await tester.enterText(
      find.widgetWithText(TextField, 'Código da turma'),
      'abc234',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Seu apelido'),
      'Lua',
    );
    await _tap(tester, find.text('Entrar'));

    expect(_headings(), containsAllInOrder(['Trilha', 'Módulos']));

    await _tap(tester, find.text('Continuar'));
    await _tap(tester, find.text('Lição de exemplo 1'));
    expect(
      _headings(),
      containsAllInOrder([
        'Módulo de exemplo',
        'Lição de exemplo 1',
        'Narração',
      ]),
    );

    await _tap(tester, find.text('Termo de exemplo'));
    expect(_headings(), contains('Termo de exemplo'));
    await _tap(tester, find.text('Fechar'));
    await _tap(tester, find.text('Glossário'));
    expect(_headings(), containsAllInOrder(['Glossário', 'Termo de exemplo']));
    await _tap(tester, find.text('Fechar'));

    await _tap(tester, find.byTooltip('Back'));
    await _tap(tester, find.byTooltip('Back'));
    await _tap(tester, find.text('Medalhas'));
    expect(_headings(), containsAllInOrder(['Medalhas', 'Meta da turma']));
    handle.dispose();
  });
}
