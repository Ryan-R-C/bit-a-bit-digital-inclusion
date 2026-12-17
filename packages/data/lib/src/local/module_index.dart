import 'package:domain/domain.dart';
import 'package:sembast/sembast.dart';

import '../codecs/catalog_codec.dart';
import '../codecs/rules_codec.dart';
import 'local_store.dart';

/// What the device knows about the content: the installed version of each
/// module and the last catalog and rules downloaded, for offline use.
final class ModuleIndex {
  ModuleIndex(this._db);

  final Database _db;

  /// Installed version of each module.
  Future<Map<String, int>> installedVersions() async {
    final json = await appStore.record(AppKeys.installedModules).get(_db);
    return {
      for (final MapEntry(:key, :value)
          in ((json as Map<String, Object?>?) ?? const {}).entries)
        key: value! as int,
    };
  }

  /// Marks [entry] as installed and returns the version it replaces. One
  /// write, so the switch to the new version is atomic.
  Future<int?> install(CatalogEntry entry) => _db.transaction((txn) async {
        final record = appStore.record(AppKeys.installedModules);
        final current = {
          ...((await record.get(txn) as Map<String, Object?>?) ?? const {}),
        };
        final previous = current[entry.id] as int?;
        current[entry.id] = entry.version;
        await record.put(txn, current);
        return previous;
      });

  Future<Catalog?> catalog() async {
    final text = await appStore.record(AppKeys.catalog).get(_db) as String?;
    return text == null ? null : decodeCatalog(text);
  }

  Future<GameRules?> rules() async {
    final text = await appStore.record(AppKeys.rules).get(_db) as String?;
    return text == null ? null : decodeRules(text);
  }

  /// Keeps the raw texts, already checked by the caller.
  Future<void> saveContent({required String catalog, required String rules}) =>
      _db.transaction((txn) async {
        await appStore.record(AppKeys.catalog).put(txn, catalog);
        await appStore.record(AppKeys.rules).put(txn, rules);
      });
}
