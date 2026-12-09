import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

import 'io_blob_store.dart';
import 'local_storage.dart';

/// Android (and the other platforms with a file system).
Future<LocalStorage> openLocalStorage() async {
  final root = await getApplicationSupportDirectory();
  final db = await databaseFactoryIo.openDatabase(
    '${root.path}${Platform.pathSeparator}app.db',
  );
  return LocalStorage(
    db: db,
    blobs: IoBlobStore(
      Directory('${root.path}${Platform.pathSeparator}modules'),
    ),
  );
}
