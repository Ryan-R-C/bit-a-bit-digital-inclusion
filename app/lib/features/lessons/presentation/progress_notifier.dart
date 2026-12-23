import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';

/// The student's progress, loaded from the device and saved after each
/// attempt (RN-34). Each saved state also goes to the sync queue.
final progressProvider =
    AsyncNotifierProvider<ProgressNotifier, StudentProgress>(
      ProgressNotifier.new,
    );

class ProgressNotifier extends AsyncNotifier<StudentProgress> {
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
    final current = await future;
    final modules = await (await ref.read(moduleRepositoryProvider.future))
        .downloadedModules();
    await _store(
      current.recordAttempt(moduleId, result, rules).keepMedals(modules),
    );
  }

  /// Records that the narration of a lesson was listened to the end (the
  /// narration medal, RN-30), unless it already was.
  Future<void> recordNarrationCompleted(
    String moduleId,
    String lessonId,
  ) async {
    final current = await future;
    if (current.lesson(moduleId, lessonId).narrationCompleted) return;
    final modules = await (await ref.read(moduleRepositoryProvider.future))
        .downloadedModules();
    await _store(
      current.recordNarrationCompleted(moduleId, lessonId).keepMedals(modules),
    );
  }

  Future<void> _store(StudentProgress next) async {
    await (await ref.read(progressRepositoryProvider.future)).save(next);
    await (await ref.read(syncQueueProvider.future)).enqueue(next);
    state = AsyncData(next);
  }
}
