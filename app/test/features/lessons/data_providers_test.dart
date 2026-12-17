import 'dart:convert';
import 'dart:io';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/local_storage.dart';
import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sembast/sembast_memory.dart';

/// Serves the example content of `packages/content` from memory.
final class _ExampleContent implements ContentRemote {
  static const root = '../packages/content/test/fixtures/content';

  List<int> _bytes(String path) => File('$root/$path').readAsBytesSync();

  @override
  Future<String> fetchText(String path) async => utf8.decode(_bytes(path));

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) =>
      Stream.value(_bytes(path).sublist(start));
}

void main() {
  Future<ProviderContainer> container({ContentRemote? remote}) async {
    final storage = LocalStorage(
      db: await newDatabaseFactoryMemory().openDatabase('app.db'),
      blobs: MemoryBlobStore(),
    );
    final container = ProviderContainer(
      overrides: [
        localStorageProvider.overrideWith((ref) async => storage),
        contentRemoteProvider.overrideWithValue(remote),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('without a content origin nothing can be downloaded', () async {
    final c = await container();

    expect(await c.read(contentUpdaterProvider.future), isNull);
    expect(await c.read(moduleDownloaderProvider.future), isNull);
    expect(
      await (await c.read(moduleRepositoryProvider.future)).downloadedModules(),
      isEmpty,
    );
  });

  test(
    'RN-33 a module downloaded through the providers is read back',
    () async {
      final c = await container(remote: _ExampleContent());
      final catalog =
          await (await c.read(contentUpdaterProvider.future))!.refresh();
      await (await c.read(moduleDownloaderProvider.future))!
          .download(catalog.modules.single);

      final modules = await (await c.read(moduleRepositoryProvider.future))
          .downloadedModules();
      expect(modules.single.id, 'example-module');
      expect(await (await c.read(syncQueueProvider.future)).pending(), isNull);
      expect(
        (await (await c.read(
          progressRepositoryProvider.future,
        ))
                .load())
            .lessons,
        isEmpty,
      );
    },
  );
}
