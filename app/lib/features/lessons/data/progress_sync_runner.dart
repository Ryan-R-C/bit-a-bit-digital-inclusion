import 'package:domain/domain.dart';

/// Runs the progress sync (RN-34 and RN-35) whenever something triggers it,
/// one run at a time.
///
/// There is no connectivity check: a push that fails waits for the next
/// trigger, which is how "when the network comes back" is approximated.
final class ProgressSyncRunner {
  ProgressSyncRunner({
    required this.load,
    required this.onSent,
    this.timeout = const Duration(minutes: 1),
  });

  /// Builds the sync once the local storage is open.
  final Future<ProgressSync> Function() load;

  /// Called after the server progress was saved on the device.
  final Future<void> Function() onSent;

  /// How long a push may take before it counts as failed, so a request that
  /// never answers does not block the runs that come after it.
  final Duration timeout;

  Future<void>? _running;
  bool _again = false;

  /// Syncs now. A call made while a sync is running asks for exactly one
  /// more run after it, so what was saved meanwhile is not left waiting.
  Future<void> run() {
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _runUntilSettled();
  }

  Future<void> _runUntilSettled() async {
    try {
      do {
        _again = false;
        await _runOnce();
      } while (_again);
    } finally {
      _running = null;
    }
  }

  Future<void> _runOnce() async {
    final sync = await load();
    final outcome = await ProgressSync(
      repository: sync.repository,
      queue: sync.queue,
      remote: _TimedRemote(sync.remote, timeout),
    ).run();
    if (outcome == SyncOutcome.sent) await onSent();
  }
}

final class _TimedRemote implements ProgressRemote {
  const _TimedRemote(this._remote, this._timeout);

  final ProgressRemote _remote;
  final Duration _timeout;

  @override
  Future<StudentProgress> push(StudentProgress progress) =>
      _remote.push(progress).timeout(_timeout);
}
