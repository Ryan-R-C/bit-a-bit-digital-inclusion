import '../ports/repositories.dart';
import 'student_progress.dart';

/// How a [ProgressSync.run] ended.
enum SyncOutcome {
  /// The queue was empty, so the server was not called.
  nothingToSend,

  /// The server took what was waiting.
  sent,

  /// Nothing was waiting, and the server progress was brought to the
  /// device (see [ProgressSync.run]'s `fetch`).
  fetched,

  /// The push failed; everything stays on the device to be sent later.
  failed,
}

/// Sends the progress waiting in the queue and brings the server progress
/// back to the device (RN-34 and RN-35). The caller decides when to run it,
/// such as when the network comes back.
final class ProgressSync {
  const ProgressSync({
    required this.repository,
    required this.queue,
    required this.remote,
  });

  final ProgressRepository repository;
  final SyncQueue queue;
  final ProgressRemote remote;

  /// With [fetch], it asks the server even when nothing is waiting, so a
  /// student who enters the class on a new phone gets their progress back
  /// (RN-51), and progress made on another device arrives at start.
  Future<SyncOutcome> run({bool fetch = false}) async {
    final pending = await queue.pending();
    if (pending == null) {
      return fetch ? _fetch() : SyncOutcome.nothingToSend;
    }

    final StudentProgress server;
    try {
      server = await remote.push(pending);
    } on Exception {
      return SyncOutcome.failed;
    }

    // Loaded after the push, so what was recorded meanwhile is not lost.
    final local = await repository.load();
    await repository.save(local.merge(server));
    // Only after the save: if the app closes in between, the queue sends
    // again, which is harmless, and the server progress is not missed.
    await queue.markSent(pending);
    return SyncOutcome.sent;
  }

  Future<SyncOutcome> _fetch() async {
    final StudentProgress server;
    try {
      server = await remote.push(StudentProgress.empty);
    } on Exception {
      return SyncOutcome.failed;
    }
    final local = await repository.load();
    final merged = local.merge(server);
    if (merged != local) await repository.save(merged);
    return SyncOutcome.fetched;
  }
}
