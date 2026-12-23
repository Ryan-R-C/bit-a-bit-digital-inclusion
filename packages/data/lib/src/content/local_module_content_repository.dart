import 'dart:convert';
import 'dart:typed_data';

import '../local/module_index.dart';
import '../storage/blob_store.dart';
import 'module_content.dart';
import 'module_content_codec.dart';

/// The text, images and narration of the downloaded modules, read without
/// network (RN-33).
final class LocalModuleContentRepository
    implements ModuleContentRepository, NarrationRepository {
  LocalModuleContentRepository({required this._index, required this._blobs});

  final ModuleIndex _index;
  final BlobStore _blobs;
  final _cache = <(String, int), ModuleContent>{};

  @override
  Future<ModuleContent?> content(String moduleId) async {
    final version = (await _index.installedVersions())[moduleId];
    return version == null ? null : _load(moduleId, version);
  }

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async {
    final version = (await _index.installedVersions())[moduleId];
    if (version == null) return null;
    final image = (await _load(moduleId, version)).images[imageId];
    if (image == null) return null;
    return _blobs.read(blobKey(moduleId, version, image.file));
  }

  @override
  Future<String?> narrationKey(String moduleId, String lessonId) async {
    final version = (await _index.installedVersions())[moduleId];
    if (version == null) return null;
    final audio = (await _load(moduleId, version)).lesson(lessonId)?.audio;
    if (audio == null) return null;
    final key = blobKey(moduleId, version, audio.file);
    return await _blobs.length(key) > 0 ? key : null;
  }

  Future<ModuleContent> _load(String id, int version) async {
    final cached = _cache[(id, version)];
    if (cached != null) return cached;
    Future<String> read(String path) async {
      final bytes = await _blobs.read(blobKey(id, version, path));
      if (bytes == null) throw FormatException('Missing $id/$path.');
      return utf8.decode(bytes);
    }

    final moduleJson = await read('module.json');
    final lessonIds = _lessonIds(moduleJson);
    final lessons = {
      for (final lessonId in lessonIds)
        'lessons/$lessonId.json': await read('lessons/$lessonId.json'),
    };
    return _cache[(id, version)] = decodeModuleContent(
      moduleJson,
      (path) => lessons[path] ?? (throw FormatException('Missing $path.')),
    );
  }

  List<String> _lessonIds(String moduleJson) {
    final lessons = (jsonDecode(moduleJson) as Map<String, Object?>)['lessons'];
    return lessons is List ? lessons.whereType<String>().toList() : const [];
  }
}
