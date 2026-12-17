import 'package:domain/domain.dart';
import 'package:sembast/sembast.dart';

import '../codecs/progress_codec.dart';
import 'local_store.dart';

/// The progress, saved on the device first (RN-34).
final class LocalProgressRepository implements ProgressRepository {
  LocalProgressRepository(this._db);

  final DatabaseClient _db;

  @override
  Future<StudentProgress> load() async {
    final json = await appStore.record(AppKeys.progress).get(_db);
    return json == null ? StudentProgress.empty : decodeProgress(json);
  }

  @override
  Future<void> save(StudentProgress progress) =>
      appStore.record(AppKeys.progress).put(_db, encodeProgress(progress));
}

/// The sync queue as one merged snapshot (RN-34 and RN-35). Since the
/// merge is commutative, associative and idempotent, sending the snapshot
/// again is harmless.
final class LocalSyncQueue implements SyncQueue {
  LocalSyncQueue(this._db);

  final Database _db;
  final _record = appStore.record(AppKeys.syncPending);

  @override
  Future<void> enqueue(StudentProgress progress) =>
      _db.transaction((txn) async {
        final current = await _read(txn);
        await _record.put(
          txn,
          encodeProgress(current?.merge(progress) ?? progress),
        );
      });

  @override
  Future<StudentProgress?> pending() => _read(_db);

  /// Empties the queue only if nothing came after [sent]; otherwise the
  /// newer snapshot stays (it already includes [sent]).
  @override
  Future<void> markSent(StudentProgress sent) => _db.transaction((txn) async {
        if (await _read(txn) == sent) await _record.delete(txn);
      });

  Future<StudentProgress?> _read(DatabaseClient client) async {
    final json = await _record.get(client);
    return json == null ? null : decodeProgress(json);
  }
}
