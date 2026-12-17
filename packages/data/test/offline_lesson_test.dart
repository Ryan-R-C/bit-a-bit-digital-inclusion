import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:test/test.dart';

import 'fake_server.dart';

/// Done criterion of etapa 8: the module is downloaded, the network goes
/// away and a whole lesson runs; the sync queue is still there after the
/// app is opened again.
void main() {
  test(
      'RN-33 and RN-34 a whole lesson runs offline and the queue survives '
      'reopening the app', () async {
    final factory = databaseFactoryMemoryFs;
    const dbName = 'offline-lesson.db';
    await factory.deleteDatabase(dbName);
    final blobs = SembastBlobStore(factory, prefix: 'offline-lesson');
    await blobs.deleteVersion('example-module', 1);
    final server = FakeContentServer();

    // Online: catalog, rules and the module. The network drops once.
    var db = await factory.openDatabase(dbName);
    var index = ModuleIndex(db);
    final catalog = await ContentUpdater(
      remote: server,
      index: index,
    ).refresh();
    final downloader = ModuleDownloader(
      remote: server,
      blobs: blobs,
      index: index,
    );
    server.dropAfterBytes = 3000;
    await expectLater(
      downloader.download(catalog.modules.single),
      throwsA(isA<ContentUnavailableException>()),
    );
    server.dropAfterBytes = null;
    await downloader.download(catalog.modules.single);

    // Offline from here on.
    server.offline = true;
    final rules = (await index.rules())!;
    final module = (await LocalModuleRepository(
      index: index,
      blobs: blobs,
    ).module('example-module'))!;
    final lesson = module.lessons.first;
    var attempt = Attempt.start(lesson);
    while (!attempt.isFinished) {
      (attempt, _) = attempt.answer(attempt.currentQuestion!.correctAnswer);
    }
    final progress = StudentProgress.empty
        .recordAttempt(module.id, attempt.result, rules)
        .keepMedals([module]);
    await LocalProgressRepository(db).save(progress);
    await LocalSyncQueue(db).enqueue(progress);
    await db.close();
    await blobs.close();

    // The app is opened again, still offline.
    db = await factory.openDatabase(dbName);
    index = ModuleIndex(db);
    final reopened = await LocalProgressRepository(db).load();
    expect(reopened, progress);
    expect(await LocalSyncQueue(db).pending(), progress);
    expect(reopened.lesson(module.id, lesson.id).completed, isTrue);
    expect(
      totalPoints(reopened, rules),
      rules.pointsPerCompletedLesson +
          lesson.questions.length * rules.pointsPerCorrectAnswer,
    );
    expect(
      await LocalModuleRepository(
        index: index,
        blobs: blobs,
      ).downloadedModules(),
      hasLength(1),
    );
    await db.close();
  });
}
