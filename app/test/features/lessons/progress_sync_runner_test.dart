import 'dart:async';
import 'dart:io';

import 'package:app/features/classroom/data/supabase_config.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/local_storage.dart';
import 'package:app/features/lessons/data/progress_sync_runner.dart';
import 'package:app/features/lessons/data/supabase_progress_remote.dart';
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

final _module = Module(
  id: 'm1',
  lessons: [
    for (final id in ['l1', 'l2'])
      Lesson(
        id: id,
        questions: [
          BuildAnswerQuestion(
            id: 'q1',
            explanation: 'e',
            words: ['a'],
            answer: ['a'],
          ),
        ],
      ),
  ],
);

AttemptResult _perfect(String lessonId) => AttemptResult(
  lessonId: lessonId,
  score: LessonScore(correctCount: 1, questionCount: 1),
);

StudentProgress _completed(String lessonId) =>
    StudentProgress().recordAttempt('m1', _perfect(lessonId), _rules);

final class _Modules implements ModuleRepository {
  @override
  Future<List<Module>> downloadedModules() async => [_module];

  @override
  Future<Module?> module(String id) async => _module;
}

/// A server that keeps the greatest progress, like the database does. While
/// [gate] is set, pushes wait for it.
final class _FakeRemote implements ProgressRemote {
  StudentProgress server = StudentProgress.empty;
  final pushed = <StudentProgress>[];
  Completer<void>? gate;
  Object? failure;
  int inFlight = 0;
  int maxInFlight = 0;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    pushed.add(progress);
    inFlight++;
    if (inFlight > maxInFlight) maxInFlight = inFlight;
    try {
      await gate?.future;
      await Future<void>.delayed(Duration.zero);
      if (failure case final failure?) throw failure;
      return server = server.merge(progress);
    } finally {
      inFlight--;
    }
  }
}

/// Lets pending work run until [condition] holds.
Future<void> _until(bool Function() condition) async {
  for (var i = 0; i < 100 && !condition(); i++) {
    await Future<void>.delayed(Duration.zero);
  }
  expect(condition(), isTrue);
}

void main() {
  late LocalStorage storage;

  setUp(() async {
    storage = LocalStorage(
      db: await newDatabaseFactoryMemory().openDatabase('app.db'),
      blobs: MemoryBlobStore(),
    );
  });

  ProviderContainer container([ProgressRemote? remote]) {
    final container = ProviderContainer(
      overrides: [
        localStorageProvider.overrideWith((ref) async => storage),
        moduleRepositoryProvider.overrideWith((ref) async => _Modules()),
        if (remote != null) progressRemoteProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  Future<StudentProgress> stored(ProviderContainer c) async =>
      (await c.read(progressRepositoryProvider.future)).load();

  Future<StudentProgress?> queued(ProviderContainer c) async =>
      (await c.read(syncQueueProvider.future)).pending();

  /// Progress on the device and waiting to be sent.
  Future<void> seed(ProviderContainer c, StudentProgress progress) async {
    await (await c.read(progressRepositoryProvider.future)).save(progress);
    await (await c.read(syncQueueProvider.future)).enqueue(progress);
  }

  test('without a Supabase project there is no runner, and attempts are '
      'still saved and queued', () async {
    final c = container();

    expect(c.read(supabaseClientProvider), isNull);
    expect(c.read(progressSyncProvider), isNull);
    await c
        .read(progressProvider.notifier)
        .recordAttempt('m1', _perfect('l1'), _rules);

    expect((await stored(c)).lesson('m1', 'l1').completed, isTrue);
    expect((await queued(c))!.lesson('m1', 'l1').completed, isTrue);
  });

  test('RN-35 a lesson completed only on the server shows up, with the '
      'medals recalculated', () async {
    final remote = _FakeRemote()..server = _completed('l2');
    final c = container(remote);
    await seed(c, _completed('l1'));
    await c.read(progressProvider.future);

    await c.read(progressSyncProvider)!.run();

    final state = c.read(progressProvider).value!;
    expect(state.lesson('m1', 'l2').completed, isTrue);
    expect(state.keptMedals, contains(const ModuleCompletedMedal('m1')));
    expect(await stored(c), state);
    // What came from the server is not queued back.
    expect(await queued(c), isNull);
  });

  test('RN-51 a fetch with nothing waiting brings the server progress, as '
      'on a new phone', () async {
    final remote = _FakeRemote()..server = _completed('l2');
    final c = container(remote);
    await c.read(progressProvider.future);

    await c.read(progressSyncProvider)!.run();
    expect(remote.pushed, isEmpty, reason: 'nothing waiting, no fetch');

    await c.read(progressSyncProvider)!.run(fetch: true);
    expect(remote.pushed, [StudentProgress.empty]);
    final state = c.read(progressProvider).value!;
    expect(state.lesson('m1', 'l2').completed, isTrue);
    expect(await stored(c), state);
    expect(await queued(c), isNull);
  });

  test('a fetch asked during a run is not lost', () async {
    final remote = _FakeRemote()..gate = Completer<void>();
    final c = container(remote);
    await seed(c, _completed('l1'));
    await c.read(progressProvider.future);
    final runner = c.read(progressSyncProvider)!;

    final first = runner.run();
    await _until(() => remote.pushed.length == 1);
    final second = runner.run(fetch: true);
    remote
      ..server = remote.server.merge(_completed('l2'))
      ..gate!.complete();
    await Future.wait([first, second]);

    expect(remote.pushed, hasLength(2));
    expect(
      c.read(progressProvider).value!.lesson('m1', 'l2').completed,
      isTrue,
    );
  });

  test('RN-34 an attempt recorded during a push is not lost, and a second '
      'run sends it', () async {
    final remote = _FakeRemote()
      ..server = StudentProgress().recordNarrationCompleted('m1', 'l1')
      ..gate = Completer<void>();
    final c = container(remote);
    await seed(c, _completed('l1'));
    await c.read(progressProvider.future);

    final first = c.read(progressSyncProvider)!.run();
    await _until(() => remote.pushed.length == 1);
    await c
        .read(progressProvider.notifier)
        .recordAttempt('m1', _perfect('l2'), _rules);
    expect((await queued(c))!.lesson('m1', 'l2').completed, isTrue);
    remote.gate!.complete();
    await first;

    expect(remote.pushed, hasLength(2));
    expect(remote.server.lesson('m1', 'l2').completed, isTrue);
    for (final progress in [await stored(c), c.read(progressProvider).value!]) {
      expect(progress.lesson('m1', 'l2').completed, isTrue);
      expect(progress.lesson('m1', 'l1').narrationCompleted, isTrue);
    }
    expect(await queued(c), isNull);
  });

  test('triggers during a run make one push at a time and only one more '
      'run', () async {
    final remote = _FakeRemote()..gate = Completer<void>();
    final c = container(remote);
    await seed(c, _completed('l1'));
    final runner = c.read(progressSyncProvider)!;

    final first = runner.run();
    await _until(() => remote.pushed.length == 1);
    await (await c.read(syncQueueProvider.future)).enqueue(_completed('l2'));
    final others = <Future<void>>[runner.run(), runner.run(), runner.run()];
    remote.gate!.complete();
    await Future.wait([first, ...others]);

    expect(remote.pushed, hasLength(2));
    expect(remote.maxInFlight, 1);
  });

  test('RN-35 an attempt does not overwrite what a sync saved before the '
      'refresh', () async {
    final c = container();
    await c.read(progressProvider.future);
    // As the sync does, straight to the device.
    await (await c.read(progressRepositoryProvider.future))
        .save(_completed('l2'));

    await c
        .read(progressProvider.notifier)
        .recordAttempt('m1', _perfect('l1'), _rules);

    expect((await stored(c)).lesson('m1', 'l2').completed, isTrue);
    expect((await stored(c)).lesson('m1', 'l1').completed, isTrue);
  });

  test('a failed push leaves state, repository and queue untouched', () async {
    final remote = _FakeRemote()..failure = Exception('offline');
    final c = container(remote);
    await seed(c, _completed('l1'));
    final before = await c.read(progressProvider.future);

    await c.read(progressSyncProvider)!.run();

    expect(remote.pushed, hasLength(1));
    expect(c.read(progressProvider).value, before);
    expect(await stored(c), _completed('l1'));
    expect(await queued(c), _completed('l1'));
  });

  test('an Error is not swallowed, and the next trigger still runs', () async {
    final remote = _FakeRemote()..failure = StateError('bug');
    final c = container(remote);
    await seed(c, _completed('l1'));
    final runner = c.read(progressSyncProvider)!;

    await expectLater(runner.run(), throwsStateError);
    remote.failure = null;
    await runner.run();

    expect(await queued(c), isNull);
  });

  test('a push that never answers gives up, so later triggers run', () async {
    final remote = _FakeRemote()..gate = Completer<void>();
    final c = container(remote);
    await seed(c, _completed('l1'));
    var sent = 0;
    final runner = ProgressSyncRunner(
      load: () async => ProgressSync(
        repository: await c.read(progressRepositoryProvider.future),
        queue: await c.read(syncQueueProvider.future),
        remote: remote,
      ),
      onSent: () async => sent++,
      onStudentGone: (_) async => fail('a timeout is not a gone student'),
      timeout: const Duration(milliseconds: 10),
    );

    await runner.run();
    expect(sent, 0);
    expect(await queued(c), _completed('l1'));

    remote.gate = null;
    await runner.run();
    expect(sent, 1);
  });

  Future<(ProgressSyncRunner, List<String>)> watched(
    ProviderContainer c,
    ProgressRemote remote,
  ) async {
    final events = <String>[];
    final runner = ProgressSyncRunner(
      load: () async => ProgressSync(
        repository: await c.read(progressRepositoryProvider.future),
        queue: await c.read(syncQueueProvider.future),
        remote: remote,
      ),
      onSent: () async => events.add('sent'),
      onStudentGone: (confirmed) async =>
          events.add('gone, confirmed: $confirmed'),
    );
    return (runner, events);
  }

  for (final (fetch, confirmed) in [(false, true), (true, false)]) {
    test(
      'a student gone from the server is reported once, '
      '${fetch ? 'on a fetch' : 'on a send'}, confirmed: $confirmed',
      () async {
        final remote = _FakeRemote()
          ..failure = NoStudentException(confirmed: confirmed);
        final c = container();
        if (!fetch) await seed(c, _completed('l1'));
        final (runner, events) = await watched(c, remote);

        await runner.run(fetch: fetch);

        expect(events, ['gone, confirmed: $confirmed']);
      },
    );
  }

  for (final error in <Exception>[
    const SocketException('network is down'),
    TimeoutException('no answer'),
    Exception('server error'),
  ]) {
    test('a ${error.runtimeType} does not report a gone student', () async {
      final remote = _FakeRemote()..failure = error;
      final c = container();
      await seed(c, _completed('l1'));
      final (runner, events) = await watched(c, remote);

      await runner.run();
      await runner.run(fetch: true);

      expect(events, isEmpty);
      expect(await queued(c), _completed('l1'));
    });
  }

  test('a run that reaches the server reports only what was sent', () async {
    final c = container();
    await seed(c, _completed('l1'));
    final (runner, events) = await watched(c, _FakeRemote());

    await runner.run();

    expect(events, ['sent']);
  });

  test('a saved attempt starts a sync without waiting for it', () async {
    final remote = _FakeRemote()..gate = Completer<void>();
    final c = container(remote);

    await c
        .read(progressProvider.notifier)
        .recordAttempt('m1', _perfect('l1'), _rules);
    await _until(() => remote.pushed.length == 1);
    remote.gate!.complete();

    await _until(() => remote.inFlight == 0);
    for (var i = 0; i < 100 && await queued(c) != null; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(await queued(c), isNull);
  });

  test('a listened narration starts a sync', () async {
    final remote = _FakeRemote();
    final c = container(remote);

    await c
        .read(progressProvider.notifier)
        .recordNarrationCompleted('m1', 'l1');

    await _until(() => remote.pushed.length == 1);
  });
}
