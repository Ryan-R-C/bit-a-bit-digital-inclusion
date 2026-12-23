import 'package:app/features/lessons/presentation/simplified_reading.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

/// A store that remembers the choice in a field.
final class _FakeStore implements ReadingPreferenceStore {
  _FakeStore(this.saved);

  bool saved;

  @override
  Future<bool> loadSimplified() async => saved;

  @override
  Future<void> saveSimplified(bool on) async => saved = on;
}

ProviderContainer _container(ReadingPreferenceStore store) {
  final container = ProviderContainer(
    overrides: [
      readingPreferenceStoreProvider.overrideWith((ref) async => store),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('SembastReadingPreferenceStore', () {
    test('starts with the simplified reading off', () async {
      final db = await databaseFactoryMemory.openDatabase('reading-off');
      addTearDown(db.close);

      expect(await SembastReadingPreferenceStore(db).loadSimplified(), false);
    });

    test('keeps the choice for the next time the app opens', () async {
      final db = await databaseFactoryMemory.openDatabase('reading-on');
      addTearDown(db.close);

      await SembastReadingPreferenceStore(db).saveSimplified(true);

      expect(await SembastReadingPreferenceStore(db).loadSimplified(), true);
    });
  });

  group('simplifiedReadingProvider', () {
    test('starts off and then takes the saved choice', () async {
      final container = _container(_FakeStore(true));
      final sub = container.listen(simplifiedReadingProvider, (_, _) {});
      addTearDown(sub.close);

      expect(sub.read(), false);
      await _settle();
      await _settle();
      expect(sub.read(), true);
    });

    test('saves each choice on the device', () async {
      final store = _FakeStore(false);
      final container = _container(store);
      final sub = container.listen(simplifiedReadingProvider, (_, _) {});
      addTearDown(sub.close);
      await _settle();

      container.read(simplifiedReadingProvider.notifier).choose(true);
      await _settle();

      expect(sub.read(), true);
      expect(store.saved, true);
    });

    test('a choice made before the saved one loads is the one kept', () async {
      final store = _FakeStore(false);
      final container = _container(store);
      final sub = container.listen(simplifiedReadingProvider, (_, _) {});
      addTearDown(sub.close);

      container.read(simplifiedReadingProvider.notifier).choose(true);
      await _settle();
      await _settle();

      expect(sub.read(), true);
      expect(store.saved, true);
    });

    test('stays off when the device storage cannot be opened', () async {
      final container = ProviderContainer(
        overrides: [
          readingPreferenceStoreProvider.overrideWith(
            (ref) async => throw StateError('no storage'),
          ),
        ],
      );
      addTearDown(container.dispose);
      final sub = container.listen(simplifiedReadingProvider, (_, _) {});
      addTearDown(sub.close);
      await _settle();
      await _settle();

      expect(sub.read(), false);
    });
  });
}
