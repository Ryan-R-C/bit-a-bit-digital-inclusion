import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/local_storage.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

const fixtureRoot = '../packages/content/test/fixtures/content';

/// Serves the example content of `packages/content` from memory, and a
/// second module that is only listed in the catalog.
class FixtureRemote implements ContentRemote {
  List<int> _bytes(String path) => File('$fixtureRoot/$path').readAsBytesSync();

  @override
  Future<String> fetchText(String path) async => utf8.decode(_bytes(path));

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) =>
      Stream.value(_bytes(path).sublist(start));
}

/// Fails every download with [error]; the catalog still works.
class FailingRemote extends FixtureRemote {
  FailingRemote(this.error);

  final Object error;

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) =>
      Stream.error(error);
}

/// Waits for [release] before sending the first bytes.
class GatedRemote extends FixtureRemote {
  final release = Completer<void>();

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) async* {
    await release.future;
    yield* super.fetchBytes(path, start: start);
  }
}

class FixedSpace implements StorageSpace {
  const FixedSpace(this.bytes);

  final int bytes;

  @override
  Future<int?> freeBytes() async => bytes;
}

/// Progress kept in memory.
class MemoryProgress implements ProgressRepository {
  MemoryProgress([this.value = StudentProgress.empty]);

  StudentProgress value;

  @override
  Future<StudentProgress> load() async => value;

  @override
  Future<void> save(StudentProgress progress) async => value = progress;
}

/// A device whose saved progress cannot be read.
class BrokenProgress extends MemoryProgress {
  @override
  Future<StudentProgress> load() async => throw StateError('unreadable');
}

/// Titles and descriptions of the example module, as slice A would read.
class FakeContent implements ModuleContentRepository {
  @override
  Future<ModuleContent?> content(String moduleId) async =>
      moduleId == 'example-module'
      ? ModuleContent(
          id: moduleId,
          title: 'Módulo de exemplo',
          description: 'Descrição de exemplo do módulo.',
          lessons: [
            LessonContent(
              id: 'example-lesson-1',
              title: 'Lição de exemplo 1',
              body: const [],
              simplifiedBody: const [],
              questions: const {},
            ),
            LessonContent(
              id: 'example-lesson-2',
              title:
                  'Lição de exemplo 2 com um título bem comprido para '
                  'quebrar linha',
              body: const [],
              simplifiedBody: const [],
              questions: const {},
            ),
          ],
          glossary: const {},
          images: const {},
        )
      : null;

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async => null;
}

/// Progress with lesson 1 of the example module done with [correct] of 2.
StudentProgress progressWithLesson1({int correct = 2}) => StudentProgress(
  lessons: [
    LessonProgress(
      moduleId: 'example-module',
      lessonId: 'example-lesson-1',
      best: LessonScore(correctCount: correct, questionCount: 2),
      completed: true,
    ),
  ],
);

/// The catalog of the fixture plus a module that is not downloaded.
String catalogWithExtraModule() {
  final json = jsonDecode(
    File('$fixtureRoot/catalog.json').readAsStringSync(),
  ) as Map<String, Object?>;
  (json['modules']! as List<Object?>).add({
    'id': 'other-module',
    'title': 'Outro módulo',
    'version': 1,
    'sizeBytes': 3 * 1024 * 1024,
    'files': [
      {'path': 'module.json', 'sizeBytes': 10, 'sha256': 'a' * 64},
    ],
  });
  return jsonEncode(json);
}

/// A device: memory database and files, the fixture catalog and rules, and
/// optionally the example module already downloaded.
class TestDevice {
  TestDevice._(this.storage);

  static Future<TestDevice> open({
    bool installed = false,
    bool extraModule = false,
    bool withCatalog = true,
  }) async {
    final device = TestDevice._(
      LocalStorage(
        db: await newDatabaseFactoryMemory().openDatabase('t.db'),
        blobs: MemoryBlobStore(),
      ),
    );
    final index = ModuleIndex(device.storage.db);
    if (withCatalog) {
      await index.saveContent(
        catalog: extraModule
            ? catalogWithExtraModule()
            : File('$fixtureRoot/catalog.json').readAsStringSync(),
        rules: File('$fixtureRoot/rules.json').readAsStringSync(),
      );
    }
    if (installed) {
      await ModuleDownloader(
        remote: FixtureRemote(),
        blobs: device.storage.blobs,
        index: index,
      ).download((await index.catalog())!.modules.first);
    }
    return device;
  }

  final LocalStorage storage;

  List<Override> overrides({
    ContentRemote? remote,
    ModuleDownloader? downloader,
    ProgressRepository? progress,
  }) => [
    localStorageProvider.overrideWith((ref) async => storage),
    contentRemoteProvider.overrideWithValue(remote),
    if (downloader != null)
      moduleDownloaderProvider.overrideWith((ref) async => downloader),
    progressRepositoryProvider.overrideWith(
      (ref) async => progress ?? MemoryProgress(),
    ),
    moduleContentRepositoryProvider.overrideWith((ref) async => FakeContent()),
  ];
}

Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen,
  List<Override> overrides, {
  bool dark = false,
  double textScale = 1,
}) async {
  tester.view
    ..physicalSize = const Size(400, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        home: MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: screen,
        ),
      ),
    ),
  );
  await settle(tester);
}

/// Lets real asynchronous work (database, downloads) finish between frames.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
}

String fixtureRules() => File('$fixtureRoot/rules.json').readAsStringSync();

/// The fixture catalog saying the example module is at [version].
String catalogWithVersion(int version) {
  final json = jsonDecode(
    File('$fixtureRoot/catalog.json').readAsStringSync(),
  ) as Map<String, Object?>;
  for (final module in json['modules']! as List<Object?>) {
    (module! as Map<String, Object?>)['version'] = version;
  }
  return jsonEncode(json);
}

/// Opens the device outside the fake clock: the database and the downloads
/// are real asynchronous work.
Future<TestDevice> openDevice(
  WidgetTester tester, {
  bool installed = false,
  bool extraModule = false,
  bool withCatalog = true,
}) async => (await tester.runAsync(
  () => TestDevice.open(
    installed: installed,
    extraModule: extraModule,
    withCatalog: withCatalog,
  ),
))!;
