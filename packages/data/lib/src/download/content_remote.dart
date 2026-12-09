/// Where the published content comes from. The origin is configuration,
/// never fixed in the code: until the backend exists (etapa 13), the app
/// gets it from `CONTENT_BASE_URL`.
///
/// Paths are relative to the content root: `catalog.json`, `rules.json`
/// and `modules/<id>/<path>`.
abstract interface class ContentRemote {
  /// A small text file. Throws [ContentUnavailableException].
  Future<String> fetchText(String path);

  /// The bytes of [path] from [start] on, so a download can resume. The
  /// stream fails with [ContentUnavailableException] if the network drops.
  Stream<List<int>> fetchBytes(String path, {int start = 0});
}

/// The content could not be reached (no network, server error). What was
/// already downloaded is kept, and the download resumes later.
final class ContentUnavailableException implements Exception {
  const ContentUnavailableException(this.message);

  final String message;

  @override
  String toString() => 'ContentUnavailableException: $message';
}

/// A downloaded file did not match the catalog. It was deleted, so the
/// next try downloads it again from the start.
final class CorruptDownloadException implements Exception {
  const CorruptDownloadException(this.path);

  final String path;

  @override
  String toString() => 'CorruptDownloadException: $path';
}

/// There is not enough free space for the download.
final class NotEnoughSpaceException implements Exception {
  const NotEnoughSpaceException(this.neededBytes);

  final int neededBytes;

  @override
  String toString() => 'NotEnoughSpaceException: needs $neededBytes bytes';
}

/// Free space on the device, when the platform can tell.
abstract interface class StorageSpace {
  /// Free bytes, or null when unknown. When unknown, a full disk still
  /// shows up as [NotEnoughSpaceException] from the `BlobStore`.
  Future<int?> freeBytes();
}

/// The platform cannot tell the free space.
final class UnknownStorageSpace implements StorageSpace {
  const UnknownStorageSpace();

  @override
  Future<int?> freeBytes() async => null;
}

/// A fixed amount of free space, for tests.
final class FixedStorageSpace implements StorageSpace {
  const FixedStorageSpace(this.bytes);

  final int bytes;

  @override
  Future<int?> freeBytes() async => bytes;
}
