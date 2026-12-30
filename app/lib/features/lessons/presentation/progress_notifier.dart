import 'dart:async';

import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';
import 'progress_sync_providers.dart';

/// The student's progress, loaded from the device and saved after each
/// attempt (RN-34). Each saved state also goes to the sync queue.
final progressProvider =
    AsyncNotifierProvider<ProgressNotifier, StudentProgress>(
      ProgressNotifier.new,
    );

class ProgressNotifier extends AsyncNotifier<StudentProgress> {
  Future<void>? _lastChange;

  /// Set while there is no student, so what ends late is not saved for the
  /// next one.
  bool _closed = false;

  @override
  Future<StudentProgress> build() async =>
      (await ref.watch(progressRepositoryProvider.future)).load();

  /// Records a finished attempt, keeps the medals earned so far, saves it
  /// and queues it for sync.
  Future<void> recordAttempt(
    String moduleId,
    AttemptResult result,
    GameRules rules,
  ) async {
    if (_closed) return;
    await _inOrder(
      () async =>
          _store((await _current()).recordAttempt(moduleId, result, rules)),
    );
  }

  /// Records that the narration of a lesson was listened to the end (the
  /// narration medal, RN-30), unless it already was.
  Future<void> recordNarrationCompleted(
    String moduleId,
    String lessonId,
  ) async {
    if (_closed) return;
    await _inOrder(() async {
      final current = await _current();
      if (current.lesson(moduleId, lessonId).narrationCompleted) return;
      await _store(current.recordNarrationCompleted(moduleId, lessonId));
    });
  }

  /// Takes the progress out of memory, leaving it on the device. Nothing is
  /// recorded until [reopen].
  Future<void> close() {
    _closed = true;
    return _inOrder(() async {
      await future;
      state = AsyncData(StudentProgress.empty);
    });
  }

  /// Deletes the progress on the device, with what waits to be sent.
  /// Nothing is recorded until [reopen].
  Future<void> wipe() {
    _closed = true;
    return _inOrder(() async {
      await future;
      final repository = await ref.read(progressRepositoryProvider.future);
      await repository.save(StudentProgress.empty);
      final queue = await ref.read(syncQueueProvider.future);
      if (await queue.pending() case final pending?) {
        await queue.markSent(pending);
      }
      state = AsyncData(StudentProgress.empty);
    });
  }

  /// A student is on the device again: shows what is saved on it.
  Future<void> reopen() => _inOrder(() async {
    await future;
    final repository = await ref.read(progressRepositoryProvider.future);
    state = AsyncData(await repository.load());
    _closed = false;
  });

  /// Brings in what the sync saved on the device, recalculating the medals
  /// from the merged result (RN-35). It came from the server, so it is not
  /// queued.
  Future<void> refreshFromDevice() => _inOrder(() async {
    final current = await future;
    final repository = await ref.read(progressRepositoryProvider.future);
    final stored = await repository.load();
    final next = current.merge(stored).keepMedals(await _modules());
    if (next != stored) await repository.save(next);
    if (next != current) state = AsyncData(next);
  });

  /// One change at a time, so none overwrites another one.
  Future<void> _inOrder(Future<void> Function() change) {
    final previous = _lastChange;
    final result = previous == null ? change() : previous.then((_) => change());
    // A failed change reaches its caller and does not stop the next ones.
    _lastChange = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// The in-memory progress merged with the device's, which may already
  /// have what a sync just brought from the server.
  Future<StudentProgress> _current() async {
    final current = await future;
    final repository = await ref.read(progressRepositoryProvider.future);
    return current.merge(await repository.load());
  }

  Future<List<Module>> _modules() async =>
      (await ref.read(moduleRepositoryProvider.future)).downloadedModules();

  Future<void> _store(StudentProgress changed) async {
    final next = changed.keepMedals(await _modules());
    await (await ref.read(progressRepositoryProvider.future)).save(next);
    await (await ref.read(syncQueueProvider.future)).enqueue(next);
    state = AsyncData(next);
    // The screen does not wait for the network (RN-34).
    final sync = ref.read(progressSyncProvider);
    if (sync != null) unawaited(sync.run());
  }
}
