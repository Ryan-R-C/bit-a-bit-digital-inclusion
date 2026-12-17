import '../codecs/catalog_codec.dart';
import '../codecs/rules_codec.dart';
import '../local/module_index.dart';
import 'content_remote.dart';

/// Fetches the catalog and the rules. It never downloads a module: the
/// student chooses when (decision of 09/12/2026, to spare mobile data).
final class ContentUpdater {
  ContentUpdater({required this._remote, required this._index});

  final ContentRemote _remote;
  final ModuleIndex _index;

  /// Downloads `catalog.json` and `rules.json`, checks both and keeps them.
  /// Invalid content throws [FormatException] and keeps what was there.
  Future<Catalog> refresh() async {
    final catalogText = await _remote.fetchText('catalog.json');
    final rulesText = await _remote.fetchText('rules.json');
    final catalog = decodeCatalog(catalogText);
    decodeRules(rulesText);
    await _index.saveContent(catalog: catalogText, rules: rulesText);
    return catalog;
  }
}

/// A module the student can download: new, or a newer version of one they
/// have. The screen shows [downloadBytes] and suggests the school Wi-Fi.
final class ModuleDownload {
  const ModuleDownload(this.entry, this.installedVersion);

  final CatalogEntry entry;

  /// Null for a module that was never downloaded.
  final int? installedVersion;

  bool get isUpdate => installedVersion != null;

  int get downloadBytes => entry.sizeBytes;
}

/// Modules of [catalog] that are not installed or have a newer version.
List<ModuleDownload> availableDownloads(
  Catalog catalog,
  Map<String, int> installedVersions,
) =>
    [
      for (final entry in catalog.modules)
        if ((installedVersions[entry.id] ?? 0) < entry.version)
          ModuleDownload(entry, installedVersions[entry.id]),
    ];
