import 'dart:typed_data';

/// Files of the downloaded modules (lessons, images and audio), keyed by
/// `<moduleId>/<version>/<path>`. Appending lets a download resume where
/// it stopped (RN-33).
abstract interface class BlobStore {
  /// Bytes stored for [key], or 0 when there is nothing.
  Future<int> length(String key);

  Future<void> append(String key, List<int> bytes);

  /// The whole file, or null when there is nothing.
  Future<Uint8List?> read(String key);

  Future<void> delete(String key);

  /// Removes every file of one version of a module.
  Future<void> deleteVersion(String moduleId, int version);
}

/// The key of [path] inside a module version.
String blobKey(String moduleId, int version, String path) =>
    '$moduleId/$version/$path';

/// Splits a key into the module version and the path inside it.
(String moduleId, int version, String path) splitBlobKey(String key) {
  final parts = key.split('/');
  final version = parts.length < 3 ? null : int.tryParse(parts[1]);
  if (version == null) throw ArgumentError.value(key, 'key', 'not a blob key');
  return (parts[0], version, parts.skip(2).join('/'));
}

/// Kept in memory, for tests.
final class MemoryBlobStore implements BlobStore {
  final _files = <String, BytesBuilder>{};

  @override
  Future<int> length(String key) async => _files[key]?.length ?? 0;

  @override
  Future<void> append(String key, List<int> bytes) async =>
      (_files[key] ??= BytesBuilder()).add(bytes);

  @override
  Future<Uint8List?> read(String key) async => _files[key]?.toBytes();

  @override
  Future<void> delete(String key) async => _files.remove(key);

  @override
  Future<void> deleteVersion(String moduleId, int version) async => _files
      .removeWhere((key, _) => key.startsWith(blobKey(moduleId, version, '')));
}
