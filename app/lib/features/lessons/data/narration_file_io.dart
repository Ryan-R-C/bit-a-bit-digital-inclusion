import 'package:data/data.dart';

import 'io_blob_store.dart';

/// The path of the narration file on the device, when the module files are
/// files (Android). Playing the file needs no local proxy.
String? narrationFilePath(BlobStore blobs, String key) =>
    blobs is IoBlobStore ? blobs.fileOf(key).path : null;
