import 'package:data/data.dart';
import 'package:sembast/sembast.dart';

import 'local_storage_io.dart'
    if (dart.library.js_interop) 'local_storage_web.dart'
    as platform;

/// The app database (progress, sync queue, catalog, rules and installed
/// modules) and the module files.
final class LocalStorage {
  LocalStorage({required this.db, required this.blobs});

  final Database db;
  final BlobStore blobs;

  Future<void> close() async {
    await db.close();
    final blobs = this.blobs;
    if (blobs is SembastBlobStore) await blobs.close();
  }
}

/// Opens the storage of this platform: files and sembast on Android,
/// IndexedDB on the web (the web build never imports the file system code).
Future<LocalStorage> openLocalStorage() => platform.openLocalStorage();
