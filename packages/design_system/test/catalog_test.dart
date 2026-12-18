import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the catalog shows every component and switches theme', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light(), home: const DesignCatalogPage()),
    );
    for (final section in catalogSections) {
      await tester.scrollUntilVisible(
        find.text(section.title),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(section.title), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.text('Tema escuro'),
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Tema escuro'));
    await tester.pumpAndSettle();
    final scaffold = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(scaffold).brightness, Brightness.dark);
    await tester.tap(find.text('Texto a 200%'));
    await tester.pumpAndSettle();
    expect(MediaQuery.textScalerOf(scaffold).scale(10), 20);
    expect(tester.takeException(), isNull);
  });
}
