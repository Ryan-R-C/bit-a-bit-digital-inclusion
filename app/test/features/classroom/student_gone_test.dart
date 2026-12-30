import 'dart:async';

import 'package:app/app.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/classroom/presentation/session.dart';
import 'package:app/features/classroom/presentation/teacher_session.dart';
import 'package:app/features/lessons/data/supabase_progress_remote.dart';
import 'package:app/features/lessons/presentation/progress_sync_providers.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/empty_device.dart';
import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';

const _notice =
    'Você não está mais nesta turma neste aparelho. Para continuar, entre de '
    'novo com o código da turma.';

/// Answers that the student is gone once [answer] completes.
final class _GoneRemote implements ProgressRemote {
  final answer = Completer<void>();
  bool gone = true;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    await answer.future;
    if (gone) throw const NoStudentException(confirmed: true);
    return progress;
  }
}

MemoryStudentStore _joinedStore() =>
    MemoryStudentStore()
      ..saved = Student(nickname: Nickname('Lua'), classroomId: 'c1');

void main() {
  Future<void> pumpApp(
    WidgetTester tester,
    MemoryStudentStore store,
    _GoneRemote remote,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studentStoreProvider.overrideWith((ref) async => store),
          progressRemoteProvider.overrideWithValue(remote),
          ...emptyDeviceOverrides(),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a student removed on the server goes back to the entry screen, '
      'with a notice, until they join again', (tester) async {
    final handle = tester.ensureSemantics();
    final store = _joinedStore();
    final remote = _GoneRemote();
    await pumpApp(tester, store, remote);
    await tapText(tester, 'Medalhas');
    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (context) => const Scaffold(body: Text('A lesson')),
            ),
          ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_notice), findsNothing);

    remote.answer.complete();
    await tester.pumpAndSettle();

    expect(find.text('A lesson'), findsNothing);
    expect(find.byType(EnterClassScreen), findsOneWidget);
    expect(store.saved, isNull);
    expect(
      tester.getSemantics(find.text(_notice)),
      isSemantics(label: _notice, isLiveRegion: true),
    );
    expect(find.byIcon(Icons.error_outline), findsOneWidget);

    remote.gone = false;
    await tester.enterText(
      find.widgetWithText(TextField, 'Código da turma'),
      'ABC-234',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Seu apelido'),
      'Sol',
    );
    await tapText(tester, 'Entrar');

    expect(find.text(_notice), findsNothing);
    expect(find.byType(EnterClassScreen), findsNothing);
    // The new student starts on the first tab.
    expect(tester.widget<IndexedStack>(find.byType(IndexedStack)).index, 0);
    handle.dispose();
  });

  testWidgets('the notice is gone once a teacher signs in', (tester) async {
    final remote = _GoneRemote()..answer.complete();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studentStoreProvider.overrideWith((ref) async => _joinedStore()),
          progressRemoteProvider.overrideWithValue(remote),
          teacherGatewayProvider.overrideWithValue(FakeTeacherGateway()),
          ...emptyDeviceOverrides(),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(_notice), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(EnterClassScreen)),
    );

    await container
        .read(teacherSessionProvider.notifier)
        .signIn('teacher@school.example', 'secret');
    await tester.pumpAndSettle();

    expect(container.read(removedFromClassProvider), isFalse);
  });

  testWidgets('the entry screen of a new device has no notice', (tester) async {
    await pumpApp(tester, MemoryStudentStore(), _GoneRemote());

    expect(find.byType(EnterClassScreen), findsOneWidget);
    expect(find.text(_notice), findsNothing);
  });

  for (final scale in [1.0, 2.0]) {
    for (final (name, brightness) in [
      ('light', Brightness.light),
      ('dark', Brightness.dark),
    ]) {
      testWidgets('guidelines with the notice, $name theme, text x$scale', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        final remote = _GoneRemote()..answer.complete();
        await pumpApp(tester, _joinedStore(), remote);

        expect(find.text(_notice), findsOneWidget);
        expect(tester.takeException(), isNull);
        await expectGuidelines(tester);
        handle.dispose();
      });
    }
  }
}
