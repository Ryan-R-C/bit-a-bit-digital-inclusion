import 'dart:io';
import 'dart:typed_data';

import 'package:data/data.dart';

/// Module files as files on the device, under [root]. Keys are
/// `<moduleId>/<version>/<path>`, already checked by the catalog codec.
final class IoBlobStore implements BlobStore {
  IoBlobStore(this.root);

  final Directory root;

  /// "No space left on device" on Linux and Android.
  static const _noSpaceErrorCode = 28;

  /// The file of [key] on the device; it may not exist.
  File fileOf(String key) =>
      File([root.path, ...key.split('/')].join(Platform.pathSeparator));

  @override
  Future<int> length(String key) async {
    final file = fileOf(key);
    return await file.exists() ? file.length() : 0;
  }

  @override
  Future<void> append(String key, List<int> bytes) async {
    final file = fileOf(key);
    try {
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, mode: FileMode.append, flush: true);
    } on FileSystemException catch (e) {
      if (e.osError?.errorCode == _noSpaceErrorCode) {
        throw NotEnoughSpaceException(bytes.length);
      }
      rethrow;
    }
  }

  @override
  Future<Uint8List?> read(String key) async {
    final file = fileOf(key);
    return await file.exists() ? file.readAsBytes() : null;
  }

  @override
  Future<void> delete(String key) async {
    final file = fileOf(key);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteVersion(String moduleId, int version) async {
    final dir = Directory(
      [root.path, moduleId, '$version'].join(Platform.pathSeparator),
    );
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
