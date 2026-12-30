import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

final class _Repository implements ProgressRepository {
  StudentProgress stored = StudentProgress.empty;
  int saves = 0;

  @override
  Future<StudentProgress> load() async => stored;

  @override
  Future<void> save(StudentProgress progress) async {
    saves++;
    stored = progress;
  }
}

/// Same contract as the queue of the data layer: one merged snapshot.
final class _Queue implements SyncQueue {
  StudentProgress? snapshot;
  final sent = <StudentProgress>[];

  @override
  Future<void> enqueue(StudentProgress progress) async =>
      snapshot = snapshot?.merge(progress) ?? progress;

  @override
  Future<StudentProgress?> pending() async => snapshot;

  @override
  Future<void> markSent(StudentProgress progress) async {
    sent.add(progress);
    if (snapshot == progress) snapshot = null;
  }
}

final class _Remote implements ProgressRemote {
  StudentProgress stored = StudentProgress.empty;
  final pushed = <StudentProgress>[];
  Object? failure;

  /// Runs while the push is in flight.
  Future<void> Function()? inFlight;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    pushed.add(progress);
    await inFlight?.call();
    if (failure case final failure?) throw failure;
    return stored = stored.merge(progress);
  }
}

void main() {
  final history = module('history', ['l1', 'l2']);
  final l1 = history.lessons[0];
  final l2 = history.lessons[1];

  StudentProgress record(
    StudentProgress progress,
    Lesson lesson,
    int correct,
  ) => progress.recordAttempt('history', finishAttempt(lesson, correct), rules);

  late _Repository repository;
  late _Queue queue;
  late _Remote remote;
  late ProgressSync sync;

  setUp(() {
    repository = _Repository();
    queue = _Queue();
    remote = _Remote();
    sync = ProgressSync(repository: repository, queue: queue, remote: remote);
  });

  /// What the app does when an attempt is finished (RN-34).
  Future<void> finishOnDevice(Lesson lesson, int correct) async {
    final next = record(repository.stored, lesson, correct);
    repository.stored = next;
    await queue.enqueue(next);
  }

  group('RN-34 the queue is sent to the server', () {
    test('with nothing pending, nothing is sent or saved', () async {
      expect(await sync.run(), SyncOutcome.nothingToSend);
      expect(remote.pushed, isEmpty);
      expect(queue.sent, isEmpty);
      expect(repository.saves, 0);
    });

    test('the pending progress is pushed and leaves the queue', () async {
      await finishOnDevice(l1, 9);
      final waiting = queue.snapshot!;

      expect(await sync.run(), SyncOutcome.sent);
      expect(remote.pushed, [waiting]);
      expect(queue.sent, [waiting]);
      expect(queue.snapshot, isNull);
    });

    test('a failed push leaves the queue and the device untouched', () async {
      await finishOnDevice(l1, 9);
      final waiting = queue.snapshot;
      final local = repository.stored;
      remote.failure = Exception('network down');

      expect(await sync.run(), SyncOutcome.failed);
      expect(queue.snapshot, waiting);
      expect(queue.sent, isEmpty);
      expect(repository.stored, local);
      expect(repository.saves, 0);
    });

    test('an Error is a bug and is not caught', () async {
      await finishOnDevice(l1, 9);
      remote.failure = StateError('bug');

      await expectLater(sync.run(), throwsStateError);
      expect(queue.sent, isEmpty);
    });

    test('what is enqueued during the push stays in the queue', () async {
      await finishOnDevice(l1, 9);
      final pushed = queue.snapshot!;
      remote.inFlight = () => finishOnDevice(l2, 8);

      expect(await sync.run(), SyncOutcome.sent);
      expect(queue.sent, [pushed]);
      expect(queue.snapshot?.lesson('history', 'l2').completed, isTrue);
      expect(repository.stored.lesson('history', 'l2').completed, isTrue);
    });

    test('running again with nothing new sends nothing', () async {
      await finishOnDevice(l1, 9);
      await sync.run();

      expect(await sync.run(), SyncOutcome.nothingToSend);
      expect(remote.pushed, hasLength(1));
      expect(repository.saves, 1);
    });
  });

  group('RN-51 fetching the server progress with nothing to send', () {
    test(
      'with fetch, an empty queue still brings the server progress',
      () async {
        remote.stored = record(StudentProgress.empty, l2, 8);

        expect(await sync.run(fetch: true), SyncOutcome.fetched);
        expect(remote.pushed, [StudentProgress.empty]);
        expect(queue.sent, isEmpty);
        expect(repository.stored.lesson('history', 'l2').completed, isTrue);
      },
    );

    test(
      'with fetch and nothing new on the server, nothing is saved',
      () async {
        expect(await sync.run(fetch: true), SyncOutcome.fetched);
        expect(repository.saves, 0);
      },
    );

    test('a failed fetch leaves the device untouched', () async {
      remote.failure = Exception('network down');

      expect(await sync.run(fetch: true), SyncOutcome.failed);
      expect(repository.saves, 0);
    });

    test('with fetch and something pending, it is a normal send', () async {
      await finishOnDevice(l1, 9);
      final waiting = queue.snapshot!;

      expect(await sync.run(fetch: true), SyncOutcome.sent);
      expect(remote.pushed, [waiting]);
      expect(queue.snapshot, isNull);
    });
  });

  group('RN-35 the greater progress comes back to the device', () {
    test('a lesson completed only on the server is completed here', () async {
      remote.stored = record(StudentProgress.empty, l2, 8);
      await finishOnDevice(l1, 9);

      await sync.run();
      expect(repository.stored.lesson('history', 'l2').completed, isTrue);
      expect(repository.stored.lesson('history', 'l1').completed, isTrue);
    });

    test('a worse attempt on the server does not replace ours', () async {
      remote.stored = record(StudentProgress.empty, l1, 7);
      await finishOnDevice(l1, 10);

      await sync.run();
      expect(repository.stored.lesson('history', 'l1').best?.correctCount, 10);
    });
  });
}
