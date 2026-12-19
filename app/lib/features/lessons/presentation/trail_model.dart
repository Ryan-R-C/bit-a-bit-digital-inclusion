import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';

/// One module of the catalog as the trail shows it: what the catalog says
/// plus what the device has.
final class TrailModule {
  const TrailModule({
    required this.entry,
    required this.title,
    required this.installedVersion,
    required this.module,
  });

  final CatalogEntry entry;

  /// From the module content when downloaded; otherwise made from the
  /// module id, because the catalog has no title (see the report).
  final String title;

  /// Null when the module was never downloaded.
  final int? installedVersion;

  /// The rules of the installed version, or null when not downloaded.
  final Module? module;

  String get id => entry.id;

  bool get isInstalled => installedVersion != null && module != null;

  /// A newer version than the installed one is published.
  bool get hasUpdate => isInstalled && installedVersion! < entry.version;
}

/// "historia-da-computacao" becomes "Historia da computacao": only a
/// stand-in until the catalog carries the title.
String titleFromId(String id) {
  final words = id.replaceAll('-', ' ');
  return words.isEmpty ? id : words[0].toUpperCase() + words.substring(1);
}

/// The modules of the local catalog, in trail order. Empty before the first
/// catalog is fetched.
final trailModulesProvider = FutureProvider<List<TrailModule>>((ref) async {
  final index = await ref.watch(moduleIndexProvider.future);
  final catalog = await index.catalog();
  if (catalog == null) return const [];
  final installed = await index.installedVersions();
  final modules = {
    for (final module in await (await ref.watch(
      moduleRepositoryProvider.future,
    )).downloadedModules())
      module.id: module,
  };
  final contents = await ref.watch(moduleContentRepositoryProvider.future);
  return [
    for (final entry in catalog.modules)
      TrailModule(
        entry: entry,
        title:
            (modules.containsKey(entry.id)
                ? (await contents.content(entry.id))?.title
                : null) ??
            titleFromId(entry.id),
        installedVersion: installed[entry.id],
        module: modules[entry.id],
      ),
  ];
});
