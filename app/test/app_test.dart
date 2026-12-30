import 'dart:async';

import 'package:app/app.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _NoStudentStore implements StudentStore {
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

final _overrides = [
  studentStoreProvider.overrideWith((ref) async => _NoStudentStore()),
];

void main() {
  testWidgets('app starts on the class entry, without the navigation bar', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(overrides: _overrides, child: const App()),
    );
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.title, 'Inclusão Digital (provisório)');
    expect(app.theme, isNotNull);
    expect(app.darkTheme, isNotNull);
    expect(find.byType(EnterClassScreen), findsOneWidget);
    expect(find.byType(AppNavigationBar), findsNothing);
    expect(
      app.theme!.textTheme.bodyMedium!.fontFamily,
      'packages/design_system/Atkinson Hyperlegible Next',
    );
  });

  testWidgets('debug builds open the design catalog', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: _overrides, child: const App()),
    );
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(navigator.pushNamed(designCatalogRoute));
    await tester.pumpAndSettle();
    expect(find.byType(DesignCatalogPage), findsOneWidget);
  });

  testWidgets('entry screen meets the accessibility guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      ProviderScope(overrides: _overrides, child: const App()),
    );
    await tester.pumpAndSettle();

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
