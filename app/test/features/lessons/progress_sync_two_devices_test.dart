import 'dart:async';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/local_storage.dart';
import 'package:app/features/lessons/data/progress_sync_runner.dart';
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

AttemptResult _attempt(String lessonId, {required int correct}) =>
    AttemptResult(
      lessonId: lessonId,
      score: LessonScore(correctCount: correct, questionCount: 1),
    );

final class _Modules implements ModuleRepository {
  @override
  Future<List<Module>> downloadedModules() async => [_module];

  @override
  Future<Module?> module(String id) async => _module;
}

/// The one server of the student, which keeps the greatest progress like the
/// database does, behind a network that can be switched off.
final class _FakeRemote implements ProgressRemote {
  StudentProgress server = StudentProgress.empty;
  bool online = true;
  int failed = 0;

  /// While set, the next push waits for it before reaching the server.
  Completer<void>? stall;

  /// Completes when a stalled push reaches the server.
  final arrived = Completer<void>();

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    final stalled = stall;
    stall = null;
    await stalled?.future;
    await Future<void>.delayed(Duration.zero);
    if (!online) {
      failed++;
      throw Exception('offline');
    }
    server = server.merge(progress);
    if (stalled != null) arrived.complete();
    return server;
  }
}

void main() {
  late _FakeRemote remote;

  setUp(() => remote = _FakeRemote());

  /// One device of the student, with its own storage. With [timeout], its
  /// runner gives up on a push sooner than the app's.
  Future<ProviderContainer> device(String name, {Duration? timeout}) async {
    final storage = LocalStorage(
      db: await newDatabaseFactoryMemory().openDatabase('$name.db'),
      blobs: MemoryBlobStore(),
    );
    final container = ProviderContainer(
      overrides: [
        localStorageProvider.overrideWith((ref) async => storage),
        moduleRepositoryProvider.overrideWith((ref) async => _Modules()),
        progressRemoteProvider.overrideWithValue(remote),
        if (timeout != null)
          progressSyncProvider.overrideWith(
            (ref) => ProgressSyncRunner(
              load: () async => ProgressSync(
                repository: await ref.read(progressRepositoryProvider.future),
                queue: await ref.read(syncQueueProvider.future),
                remote: remote,
              ),
              onSent: () =>
                  ref.read(progressProvider.notifier).refreshFromDevice(),
              onStudentGone: (_) async => fail('the student is not gone'),
              timeout: timeout,
            ),
          ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(progressProvider.future);
    return container;
  }

  Future<StudentProgress> stored(ProviderContainer c) async =>
      (await c.read(progressRepositoryProvider.future)).load();

  Future<StudentProgress?> queued(ProviderContainer c) async =>
      (await c.read(syncQueueProvider.future)).pending();

  StudentProgress shown(ProviderContainer c) => c.read(progressProvider).value!;

  Future<void> record(
    ProviderContainer c,
    String lessonId, {
    int correct = 1,
  }) => c
      .read(progressProvider.notifier)
      .recordAttempt('m1', _attempt(lessonId, correct: correct), _rules);

  /// Also waits for a run that is already going.
  Future<void> sync(ProviderContainer c, {bool fetch = false}) =>
      c.read(progressSyncProvider)!.run(fetch: fetch);

  Future<void> expectSameAsServer(ProviderContainer c) async {
    expect(shown(c).lessons, unorderedEquals(remote.server.lessons));
    expect(await stored(c), shown(c));
    expect(await queued(c), isNull);
  }

  for (final phoneFirst in [true, false]) {
    final order = phoneFirst ? 'phone, then lab' : 'lab, then phone';

    test('RN-34 and RN-35 two devices keep everything while offline and '
        'converge when the network comes back, syncing $order', () async {
      remote.online = false;
      final phone = await device('phone');
      final lab = await device('lab');

      await record(phone, 'l1');
      await record(lab, 'l1', correct: 0);
      await record(lab, 'l2');
      await lab
          .read(progressProvider.notifier)
          .recordNarrationCompleted('m1', 'l1');
      await sync(phone);
      await sync(lab);

      expect(remote.failed, isPositive);
      expect(remote.server, StudentProgress.empty);
      for (final c in [phone, lab]) {
        expect(await queued(c), isNotNull);
        expect(await stored(c), shown(c));
      }
      expect((await queued(phone))!.lesson('m1', 'l1').completed, isTrue);
      expect((await queued(lab))!.lesson('m1', 'l2').completed, isTrue);

      remote.online = true;
      final [first, second] = phoneFirst ? [phone, lab] : [lab, phone];
      await sync(first);
      await sync(second);
      // The first one synced before the second sent anything.
      await sync(first, fetch: true);

      for (final c in [phone, lab]) {
        await expectSameAsServer(c);
        expect(shown(c).lesson('m1', 'l1').best?.correctCount, 1);
        expect(shown(c).lesson('m1', 'l1').narrationCompleted, isTrue);
        expect(shown(c).lesson('m1', 'l2').completed, isTrue);
        expect(shown(c).keptMedals, contains(const ModuleCompletedMedal('m1')));
      }
    });
  }

  test('RN-34 a push that times out keeps the queue, and both its resend and '
      'its late arrival leave the two devices right', () async {
    final stall = Completer<void>();
    remote.stall = stall;
    final phone = await device(
      'phone',
      timeout: const Duration(milliseconds: 100),
    );
    final lab = await device('lab');

    // Saved and queued without the run an attempt starts, so that exactly
    // one run meets the stalled push.
    final attempt = StudentProgress().recordAttempt(
      'm1',
      _attempt('l1', correct: 1),
      _rules,
    );
    await (await phone.read(progressRepositoryProvider.future)).save(attempt);
    await (await phone.read(syncQueueProvider.future)).enqueue(attempt);

    await sync(phone);
    expect(remote.server, StudentProgress.empty);
    expect(await queued(phone), attempt);
    expect(await stored(phone), attempt);

    await sync(phone);
    expect(remote.server, attempt);
    expect(await queued(phone), isNull);

    await record(lab, 'l2');
    await sync(lab);
    stall.complete();
    await remote.arrived.future;
    await sync(phone, fetch: true);

    expect(remote.server.lesson('m1', 'l1').completed, isTrue);
    expect(remote.server.lesson('m1', 'l2').completed, isTrue);
    await expectSameAsServer(phone);
    await expectSameAsServer(lab);
  });

  test('RN-51 a new phone gets everything once the network is back', () async {
    final old = await device('old');
    await record(old, 'l1');
    await record(old, 'l2');
    await sync(old);

    remote.online = false;
    final newPhone = await device('new');
    await sync(newPhone, fetch: true);
    expect(shown(newPhone), StudentProgress.empty);

    remote.online = true;
    await sync(newPhone, fetch: true);

    await expectSameAsServer(newPhone);
    expect(shown(newPhone), shown(old));
  });
}
