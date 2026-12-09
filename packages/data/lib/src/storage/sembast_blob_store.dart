import 'dart:typed_data';

import 'package:sembast/blob.dart';
import 'package:sembast/sembast.dart';

import 'blob_store.dart';

/// Module files in sembast, for the web (IndexedDB with `sembast_web`).
///
/// Sembast keeps an open database in memory, so each module version gets
/// its own database, opened only when used: at most one module (15 MB)
/// in memory at a time. Each file is a store of chunks, so appending never
/// rewrites what was already saved.
final class SembastBlobStore implements BlobStore {
  SembastBlobStore(this._factory, {this._prefix = 'module'});

  final DatabaseFactory _factory;
  final String _prefix;
  String? _openName;
  Database? _open;

  String _name(String moduleId, int version) =>
      '$_prefix-$moduleId-$version.db';

  Future<(Database, StoreRef<int, Blob>)> _file(String key) async {
    final (moduleId, version, path) = splitBlobKey(key);
    final name = _name(moduleId, version);
    if (_openName != name) {
      await close();
      _open = await _factory.openDatabase(name);
      _openName = name;
    }
    return (_open!, intMapStoreFactory.store(path).cast<int, Blob>());
  }

  /// Closes the module database that is open, if any.
  Future<void> close() async {
    await _open?.close();
    _open = null;
    _openName = null;
  }

  @override
  Future<int> length(String key) async {
    final (db, store) = await _file(key);
    final chunks = await store.find(db);
    return chunks.fold<int>(0, (sum, chunk) => sum + chunk.value.length);
  }

  @override
  Future<void> append(String key, List<int> bytes) async {
    final (db, store) = await _file(key);
    await store.add(db, Blob.fromList(bytes));
  }

  @override
  Future<Uint8List?> read(String key) async {
    final (db, store) = await _file(key);
    final chunks = await store.find(
      db,
      finder: Finder(sortOrders: [SortOrder(Field.key)]),
    );
    if (chunks.isEmpty) return null;
    final bytes = BytesBuilder(copy: false);
    for (final chunk in chunks) {
      bytes.add(chunk.value.bytes);
    }
    return bytes.toBytes();
  }

  @override
  Future<void> delete(String key) async {
    final (db, store) = await _file(key);
    await store.drop(db);
  }

  @override
  Future<void> deleteVersion(String moduleId, int version) async {
    final name = _name(moduleId, version);
    if (_openName == name) await close();
    await _factory.deleteDatabase(name);
  }
}
