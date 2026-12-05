import '../lessons/lesson.dart';
import '../progress/student_progress.dart';

/// Ports implemented by the data layer (etapa 8). The domain only states
/// what it needs.

/// Modules downloaded to the device (RN-33).
abstract interface class ModuleRepository {
  /// Modules available offline, in the order the trail shows them.
  Future<List<Module>> downloadedModules();

  /// The module with [id], or null if it is not downloaded.
  Future<Module?> module(String id);
}

/// Progress saved on the device first (RN-34).
abstract interface class ProgressRepository {
  Future<StudentProgress> load();

  Future<void> save(StudentProgress progress);
}

/// Progress waiting to be sent to the server (RN-34). It survives the app
/// being closed. Since merging progress is commutative and idempotent
/// (RN-35), the queue may keep a single merged snapshot.
abstract interface class SyncQueue {
  /// Adds [progress] to what is waiting, merging with it.
  Future<void> enqueue(StudentProgress progress);

  /// What is waiting, or null when nothing is.
  Future<StudentProgress?> pending();

  /// Removes what was sent, keeping anything enqueued after [sent].
  Future<void> markSent(StudentProgress sent);
}

/// The server side of the sync (etapa 14).
abstract interface class ProgressRemote {
  /// Sends [progress] and returns the server progress merged with it.
  Future<StudentProgress> push(StudentProgress progress);
}
