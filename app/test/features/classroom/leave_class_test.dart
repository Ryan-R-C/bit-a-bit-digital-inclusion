import 'package:app/features/challenges/presentation/attempt_gain.dart';
import 'package:app/features/classroom/data/classroom_gateway.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/session.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/local_storage.dart';
import 'package:app/features/lessons/presentation/progress_notifier.dart';
import 'package:app/features/lessons/presentation/progress_sync_providers.dart';
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

const _rules = GameRules(
  passingPercent: 70,
  pointsPerCompletedLesson: 10,
  pointsPerCorrectAnswer: 1,
  pointsPerLevel: 50,
);

final _student = Student(nickname: Nickname('Lua'), classroomId: 'c1');

AttemptResult _perfect(String lessonId) => AttemptResult(
  lessonId: lessonId,
  score: LessonScore(correctCount: 1, questionCount: 1),
);

final _progress = StudentProgress(
  lessons: [
    const LessonProgress(moduleId: 'm1', lessonId: 'l1', completed: true),
  ],
  keptMedals: {const PerfectLessonMedal()},
);

final class _Gateway implements ClassroomGateway {
  int left = 0;

  @override
  Future<JoinResult> join(ClassCode code, Nickname nickname) async =>
      Joined(_student);

  @override
  Future<void> leave() async => left++;
}

final class _Remote implements ProgressRemote {
  final pushed = <StudentProgress>[];

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    pushed.add(progress);
    return progress;
  }
}

final class _Modules implements ModuleRepository {
  @override
  Future<List<Module>> downloadedModules() async => const [];

  @override
  Future<Module?> module(String id) async => null;
}

/// What stays on the device: content and settings, not the student's.
const _kept = {
  'catalog': 'the catalog',
  'rules': 'the rules',
  'installedModules': 'the modules',
  'simplifiedReading': true,
};

final _records = StoreRef<String, Object?>('app');

void main() {
  late LocalStorage storage;
  late _Gateway gateway;

  setUp(() async {
    storage = LocalStorage(
      db: await newDatabaseFactoryMemory().openDatabase('leave.db'),
      blobs: MemoryBlobStore(),
    );
    gateway = _Gateway();
    for (final MapEntry(:key, :value) in _kept.entries) {
      await _records.record(key).put(storage.db, value);
    }
    await SembastStudentStore(storage.db).save(_student);
    await LocalProgressRepository(storage.db).save(_progress);
    await LocalSyncQueue(storage.db).enqueue(_progress);
  });

  ProviderContainer container([ProgressRemote? remote]) {
    final container = ProviderContainer(
      overrides: [
        localStorageProvider.overrideWith((ref) async => storage),
        moduleRepositoryProvider.overrideWith((ref) async => _Modules()),
        classroomGatewayProvider.overrideWithValue(gateway),
        if (remote != null) progressRemoteProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<StudentProgress> stored() =>
      LocalProgressRepository(storage.db).load();
  Future<StudentProgress?> queued() => LocalSyncQueue(storage.db).pending();
  Future<Student?> saved() => SembastStudentStore(storage.db).load();

  test('RN-42 leaving deletes the student, the progress and the queue, and '
      'signs out', () async {
    final c = container();
    await c.read(sessionProvider.future);
    expect(await c.read(progressProvider.future), _progress);

    await c.read(sessionProvider.notifier).leave(confirmed: true);

    expect(await saved(), isNull);
    expect(await stored(), StudentProgress.empty);
    expect(await queued(), isNull);
    expect(gateway.left, 1);
    expect(c.read(sessionProvider).value, isNull);
    expect(c.read(progressProvider).value, StudentProgress.empty);
    expect(c.read(removedFromClassProvider), isTrue);
  });

  test('signing out deletes the student, the progress and the queue, keeps '
      'the content and the settings, and shows no notice', () async {
    final c = container();
    await c.read(sessionProvider.future);

    await c.read(sessionProvider.notifier).signOut();

    expect(await saved(), isNull);
    expect(await stored(), StudentProgress.empty);
    expect(await queued(), isNull);
    expect(gateway.left, 1);
    expect(c.read(sessionProvider).value, isNull);
    expect(c.read(removedFromClassProvider), isFalse);
    for (final MapEntry(:key, :value) in _kept.entries) {
      expect(await _records.record(key).get(storage.db), value, reason: key);
    }
  });

  test('leaving keeps the downloaded content and the settings', () async {
    final c = container();

    await c.read(sessionProvider.notifier).leave(confirmed: true);

    for (final MapEntry(:key, :value) in _kept.entries) {
      expect(await _records.record(key).get(storage.db), value, reason: key);
    }
  });

  test('leaving forgets what the last attempt gave', () async {
    final c = container();
    c
        .read(attemptGainProvider.notifier)
        .set(
          AttemptGain(
            moduleId: 'm1',
            lessonId: 'l1',
            pointsGained: 1,
            pointsTotal: 1,
            level: 1,
            newMedals: const {},
          ),
        );

    await c.read(sessionProvider.notifier).leave(confirmed: true);

    expect(c.read(attemptGainProvider), isNull);
  });

  test('leaving twice, or with nobody on the device, does nothing '
      'more', () async {
    final c = container();
    await Future.wait([
      c.read(sessionProvider.notifier).leave(confirmed: true),
      c.read(sessionProvider.notifier).leave(confirmed: true),
    ]);
    await c.read(sessionProvider.notifier).leave(confirmed: true);

    expect(gateway.left, 1);
  });

  test('an attempt that ends while leaving is not left for the next '
      'student', () async {
    final c = container();
    await c.read(progressProvider.future);
    final progress = c.read(progressProvider.notifier);

    final leaving = c.read(sessionProvider.notifier).leave(confirmed: true);
    await Future<void>.delayed(Duration.zero);
    await progress.recordAttempt('m1', _perfect('l2'), _rules);
    await progress.recordNarrationCompleted('m1', 'l2');
    await leaving;

    expect(await stored(), StudentProgress.empty);
    expect(await queued(), isNull);
    expect(c.read(progressProvider).value, StudentProgress.empty);
  });

  test('the next student starts clean, their progress is recorded and the '
      'notice is gone', () async {
    final c = container();
    await c.read(sessionProvider.notifier).leave(confirmed: true);

    await c.read(sessionProvider.notifier).joined(_student);
    await c
        .read(progressProvider.notifier)
        .recordAttempt('m1', _perfect('l2'), _rules);

    expect(c.read(removedFromClassProvider), isFalse);
    expect((await stored()).lesson('m1', 'l2').completed, isTrue);
    expect((await stored()).lesson('m1', 'l1').completed, isFalse);
    expect((await queued())!.lesson('m1', 'l2').completed, isTrue);
  });

  group('unconfirmed, when the session is lost without the server saying '
      'the student is gone', () {
    Future<void> leaveUnconfirmed(ProviderContainer c) async {
      await c.read(sessionProvider.future);
      await c.read(progressProvider.future);
      await c.read(sessionProvider.notifier).leave(confirmed: false);
    }

    Future<Student?> owner() => SembastStudentStore(storage.db).previous();

    test('the progress and the queue stay hidden on the device', () async {
      final c = container();

      await leaveUnconfirmed(c);

      expect(await saved(), isNull);
      expect((await owner())!.nickname, _student.nickname);
      expect((await owner())!.classroomId, 'c1');
      expect(await stored(), _progress);
      expect(await queued(), _progress);
      expect(c.read(progressProvider).value, StudentProgress.empty);
      expect(c.read(sessionProvider).value, isNull);
      expect(c.read(removedFromClassProvider), isTrue);
      expect(gateway.left, 1);
    });

    test('an attempt that ends afterwards is dropped', () async {
      final c = container();
      await leaveUnconfirmed(c);

      await c
          .read(progressProvider.notifier)
          .recordAttempt('m1', _perfect('l2'), _rules);

      expect(await stored(), _progress);
      expect(await queued(), _progress);
    });

    for (final restart in [false, true]) {
      final when = restart ? ' after a restart' : '';

      test('RN-50 the same nickname in the same class$when keeps the '
          'progress, still waiting to be sent', () async {
        var c = container();
        await leaveUnconfirmed(c);
        if (restart) c = container();

        await c
            .read(sessionProvider.notifier)
            .joined(Student(nickname: Nickname('LUA'), classroomId: 'c1'));

        expect(c.read(progressProvider).value, _progress);
        expect(await stored(), _progress);
        expect(await queued(), _progress);
        expect(await owner(), isNull);
        expect(c.read(removedFromClassProvider), isFalse);
      });

      for (final other in [
        Student(nickname: Nickname('Sol'), classroomId: 'c1'),
        Student(nickname: Nickname('Lua'), classroomId: 'c2'),
      ]) {
        test('${other.nickname.value} in ${other.classroomId}$when starts '
            'clean', () async {
          var c = container();
          await leaveUnconfirmed(c);
          if (restart) c = container();

          await c.read(sessionProvider.notifier).joined(other);

          expect(c.read(progressProvider).value, StudentProgress.empty);
          expect(await stored(), StudentProgress.empty);
          expect(await queued(), isNull);
          expect(await owner(), isNull);
          expect((await saved())!.nickname, other.nickname);
        });
      }
    }

    test(
      'RN-34 the next sync of the same student sends what was kept',
      () async {
        final remote = _Remote();
        final c = container(remote);
        await leaveUnconfirmed(c);
        await c.read(sessionProvider.notifier).joined(_student);

        await c.read(progressSyncProvider)!.run(fetch: true);

        expect(remote.pushed, [_progress]);
        expect(await queued(), isNull);
      },
    );

    test('a later confirmed removal of the next student wipes as '
        'usual', () async {
      final c = container();
      await leaveUnconfirmed(c);
      await c.read(sessionProvider.notifier).joined(_student);

      await c.read(sessionProvider.notifier).leave(confirmed: true);

      expect(await stored(), StudentProgress.empty);
      expect(await queued(), isNull);
      expect(await owner(), isNull);
    });
  });
}
