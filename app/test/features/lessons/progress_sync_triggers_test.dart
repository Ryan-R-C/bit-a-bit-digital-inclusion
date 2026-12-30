import 'package:app/app.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/session.dart';
import 'package:app/features/lessons/presentation/progress_sync_providers.dart';
import 'package:domain/domain.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/empty_device.dart';

final _student = Student(nickname: Nickname('Ana'), classroomId: 'class-1');

final class _Store implements StudentStore {
  _Store(this.student);

  Student? student;

  @override
  Future<Student?> load() async => student;

  @override
  Future<void> save(Student student) async => this.student = student;

  @override
  Future<void> clear() async => student = null;

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}

/// Has something waiting, or never anything with [waiting] false.
final class _Queue implements SyncQueue {
  _Queue({required this.waiting});

  final bool waiting;

  @override
  Future<void> enqueue(StudentProgress progress) async {}

  @override
  Future<StudentProgress?> pending() async =>
      waiting ? StudentProgress.empty : null;

  @override
  Future<void> markSent(StudentProgress sent) async {}
}

final class _CountingRemote implements ProgressRemote {
  int pushes = 0;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    pushes++;
    return progress;
  }
}

void main() {
  late _CountingRemote remote;

  Future<ProviderContainer> pumpApp(
    WidgetTester tester,
    Student? student, {
    bool configured = true,
    bool waiting = true,
  }) async {
    remote = _CountingRemote();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...emptyDeviceOverrides(queue: _Queue(waiting: waiting)),
          studentStoreProvider.overrideWith((ref) async => _Store(student)),
          if (configured) progressRemoteProvider.overrideWithValue(remote),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
    return ProviderScope.containerOf(tester.element(find.byType(App)));
  }

  Future<void> leaveAndResume(WidgetTester tester) async {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
      await tester.pumpAndSettle();
    }
  }

  testWidgets('syncs once when the app starts with a student', (tester) async {
    await pumpApp(tester, _student);

    expect(remote.pushes, 1);
  });

  testWidgets('RN-34 syncs when the app comes back to the foreground', (
    tester,
  ) async {
    await pumpApp(tester, _student);

    await leaveAndResume(tester);

    expect(remote.pushes, 2);
  });

  testWidgets('without a student nothing syncs, until one enters a class', (
    tester,
  ) async {
    final container = await pumpApp(tester, null);
    await leaveAndResume(tester);
    expect(remote.pushes, 0);

    await container.read(sessionProvider.notifier).joined(_student);
    await tester.pumpAndSettle();

    expect(remote.pushes, 1);
  });

  testWidgets('RN-51 with nothing waiting, start, entering a class and '
      'coming back still ask the server', (tester) async {
    final container = await pumpApp(tester, null, waiting: false);
    await container.read(sessionProvider.notifier).joined(_student);
    await tester.pumpAndSettle();
    expect(remote.pushes, 1);

    await leaveAndResume(tester);
    expect(remote.pushes, 2);
  });

  testWidgets('RN-51 with nothing waiting, the app start asks the server', (
    tester,
  ) async {
    await pumpApp(tester, _student, waiting: false);

    expect(remote.pushes, 1);
  });

  testWidgets('without a Supabase project coming back does nothing', (
    tester,
  ) async {
    final container = await pumpApp(tester, _student, configured: false);

    await leaveAndResume(tester);

    expect(container.read(progressSyncProvider), isNull);
    expect(remote.pushes, 0);
  });
}
