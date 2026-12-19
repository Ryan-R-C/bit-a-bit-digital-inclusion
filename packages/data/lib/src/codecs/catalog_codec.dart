import 'json_reader.dart';

/// One file of a module package, as listed in the catalog (RN-33).
final class CatalogFile {
  const CatalogFile({
    required this.path,
    required this.sizeBytes,
    required this.sha256,
  });

  /// Relative to the module directory, with `/`.
  final String path;
  final int sizeBytes;

  /// Lowercase hexadecimal SHA-256 of the file.
  final String sha256;
}

/// One module of the catalog: what the app downloads.
final class CatalogEntry {
  const CatalogEntry({
    required this.id,
    required this.title,
    required this.version,
    required this.sizeBytes,
    required this.files,
  });

  final String id;

  /// The module title, equal to the one in `module.json`.
  final String title;
  final int version;

  /// Sum of the sizes of [files]: the download size shown to the student.
  final int sizeBytes;
  final List<CatalogFile> files;
}

/// `catalog.json`: the published modules, in the order of the trail.
final class Catalog {
  const Catalog(this.modules);

  final List<CatalogEntry> modules;

  CatalogEntry? entry(String moduleId) {
    for (final module in modules) {
      if (module.id == moduleId) return module;
    }
    return null;
  }
}

final _sha256Pattern = RegExp(r'^[0-9a-f]{64}$');
final _idPattern = RegExp(r'^[a-z0-9]+(-[a-z0-9]+)*$');

/// Reads `catalog.json`. Throws [FormatException], also for a module id or
/// file path that could escape the module directory.
Catalog decodeCatalog(String text) {
  final json = JsonReader(decodeObject(text))..checkSchemaVersion();
  return Catalog([
    for (final module in json.objects('modules'))
      CatalogEntry(
        id: _checked(module.string('id'), _idPattern.hasMatch, 'module id'),
        title: module.string('title'),
        version: module.integer('version'),
        sizeBytes: module.integer('sizeBytes'),
        files: [
          for (final file in module.objects('files'))
            CatalogFile(
              path: _checked(file.string('path'), _isSafePath, 'file path'),
              sizeBytes: file.integer('sizeBytes'),
              sha256: _checked(
                file.string('sha256'),
                _sha256Pattern.hasMatch,
                'SHA-256',
              ),
            ),
        ],
      ),
  ]);
}

bool _isSafePath(String path) =>
    path.isNotEmpty &&
    !path.startsWith('/') &&
    !path.contains(r'\') &&
    path.split('/').every((part) => part.isNotEmpty && part != '..');

String _checked(String value, bool Function(String) isValid, String what) =>
    isValid(value) ? value : throw FormatException('Invalid $what "$value".');
