import 'dart:convert';

import 'package:domain/domain.dart';

import '../codecs/catalog_codec.dart';
import '../codecs/module_codec.dart';
import '../storage/blob_store.dart';
import 'module_index.dart';

/// The downloaded modules, read without network (RN-33).
final class LocalModuleRepository implements ModuleRepository {
  LocalModuleRepository({required this._index, required this._blobs});

  final ModuleIndex _index;
  final BlobStore _blobs;
  final _cache = <(String, int), Module>{};

  /// In the order of the last catalog; modules it no longer lists last.
  @override
  Future<List<Module>> downloadedModules() async {
    final installed = await _index.installedVersions();
    final order = [
      for (final entry
          in (await _index.catalog())?.modules ?? const <CatalogEntry>[])
        entry.id,
    ];
    int position(String id) {
      final index = order.indexOf(id);
      return index < 0 ? order.length : index;
    }

    final ids = installed.keys.toList()
      ..sort((a, b) {
        final byOrder = position(a).compareTo(position(b));
        return byOrder != 0 ? byOrder : a.compareTo(b);
      });
    return [for (final id in ids) await _load(id, installed[id]!)];
  }

  @override
  Future<Module?> module(String id) async {
    final version = (await _index.installedVersions())[id];
    return version == null ? null : _load(id, version);
  }

  Future<Module> _load(String id, int version) async {
    final cached = _cache[(id, version)];
    if (cached != null) return cached;
    Future<String> read(String path) async {
      final bytes = await _blobs.read(blobKey(id, version, path));
      if (bytes == null) throw FormatException('Missing $id/$path.');
      return utf8.decode(bytes);
    }

    final moduleJson = await read('module.json');
    final lessons = {
      for (final lessonId in _lessonIds(moduleJson))
        'lessons/$lessonId.json': await read('lessons/$lessonId.json'),
    };
    return _cache[(id, version)] = decodeModule(
      moduleJson,
      (path) => lessons[path] ?? (throw FormatException('Missing $path.')),
    );
  }

  List<String> _lessonIds(String moduleJson) {
    final lessons = (jsonDecode(moduleJson) as Map<String, Object?>)['lessons'];
    return lessons is List ? lessons.whereType<String>().toList() : const [];
  }
}
