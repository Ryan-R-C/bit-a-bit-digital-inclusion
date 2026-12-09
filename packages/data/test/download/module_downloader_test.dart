import 'dart:typed_data';

import 'package:data/data.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:test/test.dart';

import '../fake_server.dart';

const moduleId = 'example-module';

void main() {
  late FakeContentServer server;
  late MemoryBlobStore blobs;
  late ModuleIndex index;
  late ModuleDownloader downloader;
  late ContentUpdater updater;

  setUp(() async {
    server = FakeContentServer();
    blobs = MemoryBlobStore();
    index = ModuleIndex(await newDatabaseFactoryMemory().openDatabase('a'));
    downloader = ModuleDownloader(remote: server, blobs: blobs, index: index);
    updater = ContentUpdater(remote: server, index: index);
  });

  Future<CatalogEntry> entry() async =>
      (await updater.refresh()).entry(moduleId)!;

  test('RN-33 downloads every file and installs the module', () async {
    await downloader.download(await entry());

    expect(await index.installedVersions(), {moduleId: 1});
    final repository = LocalModuleRepository(index: index, blobs: blobs);
    server.offline = true;
    expect((await repository.module(moduleId))!.lessons, hasLength(2));
  });

  test('an installed version is not downloaded again', () async {
    final catalogEntry = await entry();
    await downloader.download(catalogEntry);
    server.requests.clear();
    await downloader.download(catalogEntry);

    expect(server.requests, isEmpty);
  });

  test('RN-33 resumes where the network dropped', () async {
    final catalogEntry = await entry();
    server.dropAfterBytes = 2500;

    await expectLater(
      downloader.download(catalogEntry),
      throwsA(isA<ContentUnavailableException>()),
    );
    expect(await index.installedVersions(), isEmpty);

    server
      ..dropAfterBytes = null
      ..bytesSent = 0
      ..requests.clear();
    await downloader.download(catalogEntry);

    expect(server.bytesSent, server.totalModuleBytes - 2500);
    expect(server.requests.any((request) => request.$2 > 0), isTrue);
    expect(await index.installedVersions(), {moduleId: 1});
  });

  test('a file that does not match its hash is thrown away', () async {
    final catalogEntry = await entry();
    final path = 'modules/$moduleId/media/example-gray-square.webp';
    server.files[path] = Uint8List.fromList(
      [...server.files[path]!]..[10] ^= 0xff,
    );

    await expectLater(
      downloader.download(catalogEntry),
      throwsA(
        isA<CorruptDownloadException>().having(
          (e) => e.path,
          'path',
          'media/example-gray-square.webp',
        ),
      ),
    );
    expect(await blobs.length('$moduleId/1/media/example-gray-square.webp'), 0);
    expect(await index.installedVersions(), isEmpty);
  });

  test('a file longer than the catalog says is thrown away', () async {
    final catalogEntry = await entry();
    final path = 'modules/$moduleId/module.json';
    server.files[path] = Uint8List.fromList([...server.files[path]!, 32]);

    await expectLater(
      downloader.download(catalogEntry),
      throwsA(isA<CorruptDownloadException>()),
    );
    expect(await blobs.length('$moduleId/1/module.json'), 0);
  });

  test('checks the free space before downloading', () async {
    final catalogEntry = await entry();
    final small = ModuleDownloader(
      remote: server,
      blobs: blobs,
      index: index,
      space: FixedStorageSpace(100),
    );

    await expectLater(
      small.download(catalogEntry),
      throwsA(
        isA<NotEnoughSpaceException>().having(
          (e) => e.neededBytes,
          'neededBytes',
          catalogEntry.sizeBytes,
        ),
      ),
    );
    expect(server.requests, isEmpty);
  });

  test('reports the bytes downloaded so far', () async {
    final seen = <int>[];
    final catalogEntry = await entry();
    await downloader.download(catalogEntry, onProgress: seen.add);

    expect(seen.last, catalogEntry.sizeBytes);
    expect(seen, orderedEquals([...seen]..sort()));
  });

  group('a new version of the module', () {
    setUp(() async {
      await downloader.download(await entry());
      final module =
          server.json('modules/$moduleId/module.json')! as Map<String, Object?>;
      server
        ..putJson('modules/$moduleId/module.json', {...module, 'version': 2})
        ..publish(moduleId, 2);
    });

    test('is announced with its size, and nothing is downloaded', () async {
      server.requests.clear();
      final catalog = await updater.refresh();
      final updates = availableDownloads(
        catalog,
        await index.installedVersions(),
      );

      expect(updates.single.entry.version, 2);
      expect(updates.single.installedVersion, 1);
      expect(updates.single.isUpdate, isTrue);
      expect(updates.single.downloadBytes, catalog.modules.single.sizeBytes);
      expect(server.requests, isEmpty);
    });

    test('keeps the old version working until it finishes', () async {
      final repository = LocalModuleRepository(index: index, blobs: blobs);
      server.dropAfterBytes = server.bytesSent + 1000;

      await expectLater(
        downloader.download(await entry()),
        throwsA(isA<ContentUnavailableException>()),
      );
      expect(await index.installedVersions(), {moduleId: 1});
      expect(await repository.module(moduleId), isNotNull);

      server.dropAfterBytes = null;
      await downloader.download(await entry());
      expect(await index.installedVersions(), {moduleId: 2});
      expect(await blobs.length('$moduleId/1/module.json'), 0);
      expect(await repository.module(moduleId), isNotNull);
    });
  });

  test('a new module is offered as a download, not an update', () async {
    final updates = availableDownloads(await updater.refresh(), {});

    expect(updates.single.isUpdate, isFalse);
    expect(updates.single.installedVersion, isNull);
  });

  group('ContentUpdater', () {
    test('keeps the catalog and rules for offline use', () async {
      await updater.refresh();
      server.offline = true;

      expect((await index.catalog())!.modules, hasLength(1));
      expect((await index.rules())!.passingPercent, 70);
    });

    test('rejects invalid rules and keeps the previous ones', () async {
      await updater.refresh();
      server.putJson('rules.json', {'schemaVersion': 1});

      await expectLater(updater.refresh(), throwsFormatException);
      expect((await index.rules())!.passingPercent, 70);
    });

    test('without network there is nothing cached at first', () async {
      server.offline = true;

      await expectLater(
        updater.refresh(),
        throwsA(isA<ContentUnavailableException>()),
      );
      expect(await index.catalog(), isNull);
      expect(await index.rules(), isNull);
    });
  });
}
