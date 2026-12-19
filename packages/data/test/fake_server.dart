import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:data/data.dart';

import 'fixtures.dart';

/// A simulated content server: the example content, which tests can
/// change, and a network that can drop.
final class FakeContentServer implements ContentRemote {
  FakeContentServer() : files = loadExampleContent();

  final Map<String, Uint8List> files;

  /// The network is down: every request fails.
  bool offline = false;

  /// The connection drops after sending this many bytes in total.
  int? dropAfterBytes;

  int bytesSent = 0;
  final requests = <(String path, int start)>[];

  @override
  Future<String> fetchText(String path) async {
    if (offline) throw const ContentUnavailableException('offline');
    final bytes = files[path];
    if (bytes == null) throw ContentUnavailableException('404 $path');
    return utf8.decode(bytes);
  }

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) async* {
    requests.add((path, start));
    if (offline) throw const ContentUnavailableException('offline');
    final bytes = files[path];
    if (bytes == null) throw ContentUnavailableException('404 $path');
    for (var i = start; i < bytes.length; i += 100) {
      final end = i + 100 < bytes.length ? i + 100 : bytes.length;
      final limit = dropAfterBytes;
      if (limit != null && bytesSent + (end - i) > limit) {
        final allowed = limit - bytesSent;
        if (allowed > 0) {
          bytesSent += allowed;
          yield bytes.sublist(i, i + allowed);
        }
        throw const ContentUnavailableException('connection dropped');
      }
      bytesSent += end - i;
      yield bytes.sublist(i, end);
    }
  }

  /// Puts [moduleId] at [version] in the catalog, with the hashes of its
  /// files as they are now.
  void publish(String moduleId, int version) {
    final prefix = 'modules/$moduleId/';
    final moduleFiles = [
      for (final MapEntry(:key, :value) in files.entries)
        if (key.startsWith(prefix))
          {
            'path': key.substring(prefix.length),
            'sizeBytes': value.length,
            'sha256': sha256.convert(value).toString(),
          },
    ];
    final moduleTitle =
        (jsonDecode(
              utf8.decode(
                files['$prefix'
                    'module.json']!,
              ),
            ) as Map<String, Object?>)['title']!
            as String;
    final catalog =
        jsonDecode(utf8.decode(files['catalog.json']!)) as Map<String, Object?>;
    final modules = (catalog['modules']! as List<Object?>)
      ..removeWhere((m) => (m! as Map<String, Object?>)['id'] == moduleId)
      ..add({
        'id': moduleId,
        'title': moduleTitle,
        'version': version,
        'sizeBytes': moduleFiles.fold<int>(
          0,
          (sum, file) => sum + (file['sizeBytes']! as int),
        ),
        'files': moduleFiles,
      });
    catalog['modules'] = modules;
    files['catalog.json'] = utf8.encode(jsonEncode(catalog));
  }

  void putJson(String path, Object? json) =>
      files[path] = utf8.encode(jsonEncode(json));

  Object? json(String path) => jsonDecode(utf8.decode(files[path]!));

  int get totalModuleBytes => files.entries
      .where((file) => file.key.startsWith('modules/'))
      .fold(0, (sum, file) => sum + file.value.length);
}
