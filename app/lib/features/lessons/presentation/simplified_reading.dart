import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';

import '../data/data_providers.dart';

/// Keeps the simplified reading choice on the device, so it is still there
/// when the app opens again.
abstract interface class ReadingPreferenceStore {
  /// The saved choice; off when nothing was saved.
  Future<bool> loadSimplified();

  Future<void> saveSimplified(bool on);
}

/// [ReadingPreferenceStore] in the app database (sembast; IndexedDB on the
/// web).
final class SembastReadingPreferenceStore implements ReadingPreferenceStore {
  SembastReadingPreferenceStore(this._db);

  final DatabaseClient _db;

  // Same store as the rest of the app database (`appStore` in the data
  // package, which is not exported).
  static final _record = StoreRef<String, Object?>('app')
      .record('simplifiedReading');

  @override
  Future<bool> loadSimplified() async => await _record.get(_db) == true;

  @override
  Future<void> saveSimplified(bool on) => _record.put(_db, on);
}

final readingPreferenceStoreProvider = FutureProvider<ReadingPreferenceStore>(
  (ref) async => SembastReadingPreferenceStore(
    (await ref.watch(localStorageProvider.future)).db,
  ),
);

/// Whether lessons show their simplified text (RN-05). One choice for the
/// whole app, shared by the lesson screen and the Leitura tab, and saved on
/// the device.
final simplifiedReadingProvider =
    NotifierProvider<SimplifiedReadingNotifier, bool>(
      SimplifiedReadingNotifier.new,
    );

/// Holds the simplified reading choice. It starts off and takes the saved
/// choice once the device storage answers; a choice made before that wins.
class SimplifiedReadingNotifier extends Notifier<bool> {
  var _chosen = false;

  @override
  bool build() {
    _chosen = false;
    _loadSaved();
    return false;
  }

  /// Turns the simplified reading on or off and saves the choice.
  void choose(bool on) {
    _chosen = true;
    state = on;
    _save(on);
  }

  Future<void> _loadSaved() async {
    try {
      final store = await ref.read(readingPreferenceStoreProvider.future);
      final saved = await store.loadSimplified();
      if (ref.mounted && !_chosen) state = saved;
    } on Object {
      // Without device storage the choice lives only while the app is open.
    }
  }

  Future<void> _save(bool on) async {
    try {
      final store = await ref.read(readingPreferenceStoreProvider.future);
      await store.saveSimplified(on);
    } on Object {
      // Same as above: nothing to save to.
    }
  }
}

/// The "Leitura simplificada" switch, bound to [simplifiedReadingProvider].
/// The [subtitle] says what the switch changes on each screen.
class SimplifiedReadingSwitch extends ConsumerWidget {
  const SimplifiedReadingSwitch({required this.subtitle, super.key});

  final String subtitle;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SwitchListTile(
    title: const Text('Leitura simplificada'),
    subtitle: Text(subtitle),
    contentPadding: EdgeInsets.zero,
    value: ref.watch(simplifiedReadingProvider),
    onChanged: ref.read(simplifiedReadingProvider.notifier).choose,
  );
}
