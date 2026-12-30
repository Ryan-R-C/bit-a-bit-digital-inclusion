import 'dart:async';

import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/shell/app_shell.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/lessons/module_test_support.dart';
import '../support/empty_device.dart';

/// A student who has already joined a class, so the shell shows the tabs.
final class _JoinedStudentStore implements StudentStore {
  @override
  Future<Student?> load() async =>
      Student(nickname: Nickname('Ana'), classroomId: 'class-1');

  @override
  Future<void> save(Student student) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}

/// The session never finishes loading.
final class _PendingStudentStore implements StudentStore {
  @override
  Future<Student?> load() => Completer<Student?>().future;

  @override
  Future<void> save(Student student) async {}

  @override
  Future<void> clear() async {}

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}

/// Theme and text size of each run.
const _variants = [
  ('light', false, 1.0),
  ('dark', true, 1.0),
  ('light at 200%', false, 2.0),
];

void main() {
  for (final (name, dark, textScale) in _variants) {
    for (final (index, destination) in shellDestinations.indexed) {
      testWidgets('tab ${destination.label} meets the accessibility '
          'guidelines ($name)', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpScreen(
          tester,
          const AppShell(),
          [
            ...emptyDeviceOverrides(),
            studentStoreProvider.overrideWith(
              (ref) async => _JoinedStudentStore(),
            ),
          ],
          dark: dark,
          textScale: textScale,
        );
        if (index != 0) {
          await tester.tap(
            find.descendant(
              of: find.byType(AppNavigationBar),
              matching: find.text(destination.label),
            ),
          );
          await settle(tester);
        }

        final bar = tester.widget<AppNavigationBar>(
          find.byType(AppNavigationBar),
        );
        expect(bar.currentIndex, index);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }

    testWidgets('loading state meets the accessibility guidelines ($name)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScreen(
        tester,
        const AppShell(),
        [
          studentStoreProvider.overrideWith(
            (ref) async => _PendingStudentStore(),
          ),
        ],
        dark: dark,
        textScale: textScale,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
      expect(find.byType(AppNavigationBar), findsNothing);
      await expectAccessible(tester);
      expect(tester.takeException(), isNull);
      handle.dispose();
    });
  }
}
