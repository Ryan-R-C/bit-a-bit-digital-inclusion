import 'package:domain/domain.dart';

import 'supabase_progress_remote.dart';

/// Runs the progress sync (RN-34 and RN-35) whenever something triggers it,
/// one run at a time.
///
/// There is no connectivity check: a push that fails waits for the next
/// trigger, which is how "when the network comes back" is approximated.
final class ProgressSyncRunner {
  ProgressSyncRunner({
    required this.load,
    required this.onSent,
    required this.onStudentGone,
    this.timeout = const Duration(minutes: 1),
  });

  /// Builds the sync once the local storage is open.
  final Future<ProgressSync> Function() load;

  /// Called after the server progress was saved on the device (a send or a
  /// fetch).
  final Future<void> Function() onSent;

  /// Called after a run found that the server no longer has the student of
  /// this device; `confirmed` as in [NoStudentException.confirmed].
  final Future<void> Function(bool confirmed) onStudentGone;

  /// How long a push may take before it counts as failed, so a request that
  /// never answers does not block the runs that come after it.
  final Duration timeout;

  Future<void>? _running;
  bool _again = false;
  bool _fetchAgain = false;

  /// Syncs now. A call made while a sync is running asks for exactly one
  /// more run after it, so what was saved meanwhile is not left waiting.
  ///
  /// With [fetch], the server is asked even when nothing is waiting, so
  /// progress from another device (or from before a change of phone,
  /// RN-51) reaches this one.
  Future<void> run({bool fetch = false}) {
    if (_running case final running?) {
      _again = true;
      _fetchAgain = _fetchAgain || fetch;
      return running;
    }
    return _running = _runUntilSettled(fetch);
  }

  Future<void> _runUntilSettled(bool fetch) async {
    try {
      var nextFetch = fetch;
      do {
        _again = false;
        final thisFetch = nextFetch;
        _fetchAgain = false;
        await _runOnce(fetch: thisFetch);
        nextFetch = _fetchAgain;
      } while (_again);
    } finally {
      _running = null;
    }
  }

  Future<void> _runOnce({required bool fetch}) async {
    final sync = await load();
    final remote = _WatchedRemote(sync.remote, timeout);
    final outcome = await ProgressSync(
      repository: sync.repository,
      queue: sync.queue,
      remote: remote,
    ).run(fetch: fetch);
    if (outcome == SyncOutcome.sent || outcome == SyncOutcome.fetched) {
      await onSent();
    }
    if (remote.gone case final gone?) await onStudentGone(gone.confirmed);
  }
}

/// Gives up on a push that takes too long, and notes a student the server no
/// longer has, which [ProgressSync] only reports as a failure.
final class _WatchedRemote implements ProgressRemote {
  _WatchedRemote(this._remote, this._timeout);

  final ProgressRemote _remote;
  final Duration _timeout;
  NoStudentException? gone;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    try {
      return await _remote.push(progress).timeout(_timeout);
    } on NoStudentException catch (error) {
      gone = error;
      rethrow;
    }
  }
}
