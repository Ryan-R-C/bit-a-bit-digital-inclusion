import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

/// Where the network drops during a call.
enum _Drop {
  /// The request never reaches the server.
  request,

  /// The server stores the push, but its answer never comes back.
  response,
}

/// The one server of the student. It keeps the greatest progress, like the
/// database does (RN-35).
final class _Server {
  StudentProgress stored = StudentProgress.empty;
}

/// The connection of one device to the server. It drops on the calls listed
/// in [drops], counted from 1.
final class _Network implements ProgressRemote {
  _Network(this._server);

  final _Server _server;
  final drops = <int, _Drop>{};
  final sent = <StudentProgress>[];

  /// Runs while a push is in flight.
  Future<void> Function()? inFlight;

  int get calls => sent.length;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    sent.add(progress);
    final drop = drops[calls];
    await inFlight?.call();
    if (drop == _Drop.request) throw Exception('request lost');
    _server.stored = _server.stored.merge(progress);
    if (drop == _Drop.response) throw Exception('response lost');
    return _server.stored;
  }
}

final class _Repository implements ProgressRepository {
  StudentProgress stored = StudentProgress.empty;

  @override
  Future<StudentProgress> load() async => stored;

  @override
  Future<void> save(StudentProgress progress) async => stored = progress;
}

/// Same contract as the queue of the data layer: one merged snapshot.
final class _Queue implements SyncQueue {
  StudentProgress? snapshot;

  @override
  Future<void> enqueue(StudentProgress progress) async =>
      snapshot = snapshot?.merge(progress) ?? progress;

  @override
  Future<StudentProgress?> pending() async => snapshot;

  @override
  Future<void> markSent(StudentProgress sent) async {
    if (snapshot == sent) snapshot = null;
  }
}

final class _Device {
  _Device(_Server server) : network = _Network(server);

  final _Network network;
  final repository = _Repository();
  final queue = _Queue();

  StudentProgress get progress => repository.stored;

  Future<SyncOutcome> sync({bool fetch = false}) => ProgressSync(
    repository: repository,
    queue: queue,
    remote: network,
  ).run(fetch: fetch);

  /// What the app does with each change, with or without network (RN-34).
  Future<void> keep(StudentProgress next) async {
    repository.stored = next;
    await queue.enqueue(next);
  }

  Future<void> finish(Lesson lesson, int correct) => keep(
    progress.recordAttempt('history', finishAttempt(lesson, correct), rules),
  );

  Future<void> listenToNarration(Lesson lesson) =>
      keep(progress.recordNarrationCompleted('history', lesson.id));
}

void main() {
  final history = module('history', ['l1', 'l2']);
  final l1 = history.lessons[0];
  final l2 = history.lessons[1];

  late _Server server;
  late _Device phone;
  late _Device lab;

  setUp(() {
    server = _Server();
    phone = _Device(server);
    lab = _Device(server);
  });

  LessonProgress on(StudentProgress progress, Lesson lesson) =>
      progress.lesson('history', lesson.id);

  void expectConverged() {
    expect(phone.progress, server.stored);
    expect(lab.progress, server.stored);
    expect(phone.queue.snapshot, isNull);
    expect(lab.queue.snapshot, isNull);
  }

  for (final phoneFirst in [true, false]) {
    final order = phoneFirst ? 'phone, then lab' : 'lab, then phone';

    test('RN-35 attempts made offline on two devices converge, syncing '
        '$order', () async {
      phone.network.drops[1] = _Drop.request;
      lab.network.drops[1] = _Drop.request;
      await phone.finish(l1, 9);
      await lab.finish(l1, 7);
      await lab.finish(l2, 8);
      expect(await phone.sync(), SyncOutcome.failed);
      expect(await lab.sync(), SyncOutcome.failed);
      expect(server.stored, StudentProgress.empty);

      final [first, second] = phoneFirst ? [phone, lab] : [lab, phone];
      expect(await first.sync(), SyncOutcome.sent);
      expect(await second.sync(), SyncOutcome.sent);
      // The first one synced before the second sent anything.
      expect(await first.sync(fetch: true), SyncOutcome.fetched);

      expectConverged();
      expect(on(server.stored, l1).best?.correctCount, 9);
      expect(on(server.stored, l1).completed, isTrue);
      expect(on(server.stored, l2).best?.correctCount, 8);
      expect(on(server.stored, l2).completed, isTrue);
    });
  }

  test('RN-34 a push that never reaches the server keeps the queue and the '
      'device, and the next run sends it', () async {
    phone.network.drops[1] = _Drop.request;
    await phone.finish(l1, 9);
    final waiting = phone.queue.snapshot;
    final local = phone.progress;

    expect(await phone.sync(), SyncOutcome.failed);
    expect(phone.queue.snapshot, waiting);
    expect(phone.progress, local);
    expect(server.stored, StudentProgress.empty);

    expect(await phone.sync(), SyncOutcome.sent);
    expect(server.stored, local);
    expect(phone.queue.snapshot, isNull);
  });

  test('RN-34 when the answer is lost after the server stored the push, '
      'sending it again changes nothing', () async {
    phone.network.drops[1] = _Drop.response;
    await phone.finish(l1, 9);
    await phone.listenToNarration(l1);
    final waiting = phone.queue.snapshot!;

    expect(await phone.sync(), SyncOutcome.failed);
    final stored = server.stored;
    expect(stored, waiting);
    expect(phone.queue.snapshot, waiting);

    expect(await phone.sync(), SyncOutcome.sent);
    expect(phone.network.sent, [waiting, waiting]);
    expect(server.stored, stored);
    expect(phone.progress, stored);
    expect(phone.queue.snapshot, isNull);
  });

  test('RN-34 an attempt finished during a push whose answer is lost goes '
      'with the next one', () async {
    phone.network
      ..drops[1] = _Drop.response
      ..inFlight = () => phone.finish(l2, 8);
    await phone.finish(l1, 9);

    expect(await phone.sync(), SyncOutcome.failed);
    expect(on(server.stored, l2).completed, isFalse);
    phone.network.inFlight = null;
    expect(await phone.sync(), SyncOutcome.sent);

    expect(on(server.stored, l1).completed, isTrue);
    expect(on(server.stored, l2).completed, isTrue);
    expect(phone.progress, server.stored);
    expect(phone.queue.snapshot, isNull);
  });

  test('RN-35 a worse attempt made later on the other device does not lower '
      'the best one anywhere', () async {
    await phone.finish(l1, 10);
    await phone.sync();
    // Offline since before the phone sent anything, so it knows nothing.
    lab.network.drops[1] = _Drop.request;
    await lab.finish(l1, 3);
    expect(await lab.sync(), SyncOutcome.failed);

    expect(await lab.sync(), SyncOutcome.sent);
    expect(await phone.sync(fetch: true), SyncOutcome.fetched);

    expectConverged();
    expect(on(server.stored, l1).best?.correctCount, 10);
    expect(on(server.stored, l1).maxCorrectCount, 10);
    expect(on(server.stored, l1).completed, isTrue);
  });

  test('RN-35 a narration listened on one device and the lesson completed on '
      'the other are both kept', () async {
    await phone.listenToNarration(l1);
    await lab.finish(l1, 9);

    await phone.sync();
    await lab.sync();
    await phone.sync(fetch: true);

    expectConverged();
    expect(on(server.stored, l1).narrationCompleted, isTrue);
    expect(on(server.stored, l1).completed, isTrue);
    expect(on(server.stored, l1).best?.correctCount, 9);
  });

  test('RN-51 a new phone gets everything, even after a fetch that '
      'fails', () async {
    await phone.finish(l1, 9);
    await phone.finish(l2, 8);
    await phone.listenToNarration(l2);
    await phone.sync();

    final newPhone = _Device(server);
    newPhone.network.drops[1] = _Drop.response;
    expect(await newPhone.sync(fetch: true), SyncOutcome.failed);
    expect(newPhone.progress, StudentProgress.empty);

    expect(await newPhone.sync(fetch: true), SyncOutcome.fetched);
    expect(newPhone.progress, phone.progress);
    expect(server.stored, phone.progress);
    expect(newPhone.queue.snapshot, isNull);
  });
}
