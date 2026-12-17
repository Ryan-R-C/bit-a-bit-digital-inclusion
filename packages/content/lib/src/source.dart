import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

/// Read access to content files. Paths are relative to the content root
/// and always use `/`.
abstract interface class ContentSource {
  bool fileExists(String path);
  bool directoryExists(String path);
  Uint8List readBytes(String path);
  String readString(String path);
  int fileSize(String path);

  /// All files under [directory], recursively, as paths from the root.
  List<String> listFiles(String directory);

  /// Names of the direct subdirectories of [directory].
  List<String> listDirectories(String directory);
}

/// Content read from a directory on disk.
class DirectorySource implements ContentSource {
  DirectorySource(this.root);

  final String root;

  String _native(String path) => p.joinAll([root, ...path.split('/')]);

  String _relative(String native) =>
      p.posix.joinAll(p.split(p.relative(native, from: root)));

  @override
  bool fileExists(String path) => File(_native(path)).existsSync();

  @override
  bool directoryExists(String path) => Directory(_native(path)).existsSync();

  @override
  Uint8List readBytes(String path) => File(_native(path)).readAsBytesSync();

  @override
  String readString(String path) => File(_native(path)).readAsStringSync();

  @override
  int fileSize(String path) => File(_native(path)).lengthSync();

  @override
  List<String> listFiles(String directory) {
    final dir = Directory(_native(directory));
    if (!dir.existsSync()) return const [];
    return [
      for (final entity in dir.listSync(recursive: true))
        if (entity is File) _relative(entity.path),
    ]..sort();
  }

  @override
  List<String> listDirectories(String directory) {
    final dir = Directory(_native(directory));
    if (!dir.existsSync()) return const [];
    return [
      for (final entity in dir.listSync())
        if (entity is Directory) p.basename(entity.path),
    ]..sort();
  }
}

/// Content kept in memory, for tests and tools.
class MemorySource implements ContentSource {
  MemorySource(Map<String, Uint8List> files) : _files = Map.of(files);

  final Map<String, Uint8List> _files;

  void writeBytes(String path, Uint8List bytes) => _files[path] = bytes;

  void writeString(String path, String text) =>
      _files[path] = Uint8List.fromList(utf8.encode(text));

  void delete(String path) => _files.remove(path);

  String _prefix(String directory) =>
      directory.isEmpty || directory.endsWith('/') ? directory : '$directory/';

  @override
  bool fileExists(String path) => _files.containsKey(path);

  @override
  bool directoryExists(String path) =>
      _files.keys.any((file) => file.startsWith(_prefix(path)));

  @override
  Uint8List readBytes(String path) =>
      _files[path] ?? (throw FileSystemException('Not found', path));

  @override
  String readString(String path) => utf8.decode(readBytes(path));

  @override
  int fileSize(String path) => readBytes(path).length;

  @override
  List<String> listFiles(String directory) => [
        for (final file in _files.keys)
          if (file.startsWith(_prefix(directory))) file,
      ]..sort();

  @override
  List<String> listDirectories(String directory) {
    final prefix = _prefix(directory);
    return {
      for (final file in _files.keys)
        if (file.startsWith(prefix) &&
            file.substring(prefix.length).contains('/'))
          file.substring(prefix.length).split('/').first,
    }.toList()
      ..sort();
  }
}
