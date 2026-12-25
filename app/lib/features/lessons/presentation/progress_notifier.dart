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

  @override
  Future<StudentProgress> build() async =>
      (await ref.watch(progressRepositoryProvider.future)).load();

  /// Records a finished attempt, keeps the medals earned so far, saves it
  /// and queues it for sync.
  Future<void> recordAttempt(
    String moduleId,
    AttemptResult result,
    GameRules rules,
  ) => _inOrder(
    () async =>
        _store((await _current()).recordAttempt(moduleId, result, rules)),
  );

  /// Records that the narration of a lesson was listened to the end (the
  /// narration medal, RN-30), unless it already was.
  Future<void> recordNarrationCompleted(String moduleId, String lessonId) =>
      _inOrder(() async {
        final current = await _current();
        if (current.lesson(moduleId, lessonId).narrationCompleted) return;
        await _store(current.recordNarrationCompleted(moduleId, lessonId));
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
