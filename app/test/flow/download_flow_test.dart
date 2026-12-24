import 'package:app/app.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lessons/module_test_support.dart';

Future<void> _tapText(WidgetTester tester, String text) async {
  final finder = find.text(text).first;
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  testWidgets('entry → trail → download → module → lesson, through the app', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(400, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // A first use: the catalog is known but no module is on the device yet.
    final device = await openDevice(tester);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          localStorageProvider.overrideWith((ref) async => device.storage),
          contentRemoteProvider.overrideWithValue(FixtureRemote()),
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
    await _tapText(tester, 'Entrar');

    // Trail: the module is only listed, and the student starts the download.
    expect(find.textContaining('Para baixar'), findsOneWidget);
    expect(find.text('Continuar'), findsNothing);
    final download = find.textContaining('Baixar (').first;
    await tester.ensureVisible(download);
    await tester.tap(download);
    await settle(tester);

    // Downloaded: the same tile now opens the module.
    expect(find.textContaining('Baixar ('), findsNothing);
    expect(find.textContaining('Baixado · 0 de 2 lições'), findsOneWidget);
    await _tapText(tester, 'Continuar');

    // Module and lesson read from the files that were just downloaded.
    await _tapText(tester, 'Lição de exemplo 1');
    expect(
      find.text('Parágrafo de exemplo com um termo de exemplo.'),
      findsOneWidget,
    );
    expect(find.text('Começar os desafios'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
