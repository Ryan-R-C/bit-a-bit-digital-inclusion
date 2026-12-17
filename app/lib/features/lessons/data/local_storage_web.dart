import 'package:data/data.dart';
import 'package:sembast_web/sembast_web.dart';

import 'local_storage.dart';

/// The web: everything in IndexedDB. No `path_provider` here.
Future<LocalStorage> openLocalStorage() async => LocalStorage(
      db: await databaseFactoryWeb.openDatabase('app.db'),
      blobs: SembastBlobStore(databaseFactoryWeb),
    );
