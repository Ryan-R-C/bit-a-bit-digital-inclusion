import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../codecs/catalog_codec.dart';
import '../codecs/module_codec.dart';
import '../local/module_index.dart';
import '../storage/blob_store.dart';
import 'content_remote.dart';

/// Downloads a whole module (RN-33), file by file.
///
/// - Resumes after the network drops: each file continues from the bytes
///   already saved.
/// - Checks the size and SHA-256 of each file against the catalog; a file
///   that does not match is deleted.
/// - Checks the free space first, when the platform can tell.
/// - A new version is saved beside the old one, which keeps working until
///   the new one is complete; then the switch is one write and the old
///   files are deleted. The progress is not touched (decision of
///   09/12/2026).
final class ModuleDownloader {
  ModuleDownloader({
    required this._remote,
    required this._blobs,
    required this._index,
    this._space = const UnknownStorageSpace(),
    this._flushBytes = 64 * 1024,
  });

  final ContentRemote _remote;
  final BlobStore _blobs;
  final ModuleIndex _index;
  final StorageSpace _space;
  final int _flushBytes;

  /// Downloads [entry] unless that version is already installed.
  /// [onProgress] receives the bytes of the module saved so far.
  Future<void> download(
    CatalogEntry entry, {
    void Function(int bytes)? onProgress,
  }) async {
    if ((await _index.installedVersions())[entry.id] == entry.version) return;

    var saved = 0;
    for (final file in entry.files) {
      final have = await _blobs.length(_key(entry, file));
      saved += have > file.sizeBytes ? 0 : have;
    }
    final needed = entry.sizeBytes - saved;
    final free = await _space.freeBytes();
    if (free != null && free < needed) throw NotEnoughSpaceException(needed);

    for (final file in entry.files) {
      saved += await _downloadFile(
        entry,
        file,
        (bytes) => onProgress?.call(saved + bytes),
      );
      onProgress?.call(saved);
    }

    await _checkModule(entry);
    final previous = await _index.install(entry);
    if (previous != null && previous != entry.version) {
      await _blobs.deleteVersion(entry.id, previous);
    }
  }

  String _key(CatalogEntry entry, CatalogFile file) =>
      blobKey(entry.id, entry.version, file.path);

  /// Downloads what is missing of [file] and returns the bytes added.
  Future<int> _downloadFile(
    CatalogEntry entry,
    CatalogFile file,
    void Function(int bytes) onBytes,
  ) async {
    final key = _key(entry, file);
    var have = await _blobs.length(key);
    if (have > file.sizeBytes) {
      await _blobs.delete(key);
      have = 0;
    }
    final start = have;
    if (have < file.sizeBytes) {
      final buffer = BytesBuilder(copy: false);
      Future<void> flush() async {
        if (buffer.isEmpty) return;
        await _blobs.append(key, buffer.takeBytes());
      }

      try {
        await for (final chunk in _remote.fetchBytes(
          'modules/${entry.id}/${file.path}',
          start: have,
        )) {
          have += chunk.length;
          if (have > file.sizeBytes) break;
          buffer.add(chunk);
          if (buffer.length >= _flushBytes) await flush();
          onBytes(have - start);
        }
      } finally {
        await flush();
      }
    }
    final bytes = await _blobs.read(key);
    if (have != file.sizeBytes ||
        bytes == null ||
        bytes.length != file.sizeBytes ||
        sha256.convert(bytes).toString() != file.sha256) {
      await _blobs.delete(key);
      throw CorruptDownloadException(file.path);
    }
    return file.sizeBytes - start;
  }

  /// The files match the catalog; this only catches a broken publication.
  Future<void> _checkModule(CatalogEntry entry) async {
    final files = {
      for (final file in entry.files)
        file.path: utf8.decode(
          (await _blobs.read(_key(entry, file)))!,
          allowMalformed: true,
        ),
    };
    try {
      decodeModule(
        files['module.json'] ?? (throw const FormatException('module.json')),
        (path) => files[path] ?? (throw FormatException('missing $path')),
      );
    } on FormatException {
      await _blobs.deleteVersion(entry.id, entry.version);
      throw const CorruptDownloadException('module.json');
    }
  }
}
