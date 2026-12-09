import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:test/test.dart';

const rules = GameRules(
  passingPercent: 70,
  pointsPerCompletedLesson: 10,
  pointsPerCorrectAnswer: 1,
  pointsPerLevel: 50,
);

StudentProgress completed(String lessonId, int correct) =>
    StudentProgress.empty.recordAttempt(
      'history',
      AttemptResult(
        lessonId: lessonId,
        score: LessonScore(correctCount: correct, questionCount: 10),
      ),
      rules,
    );

void main() {
  late Database db;

  setUp(() async => db = await newDatabaseFactoryMemory().openDatabase('a'));

  group('RN-34 LocalProgressRepository', () {
    test('starts empty', () async {
      expect(await LocalProgressRepository(db).load(), StudentProgress.empty);
    });

    test('loads what was saved', () async {
      final progress = completed('l1', 9);
      await LocalProgressRepository(db).save(progress);

      expect(await LocalProgressRepository(db).load(), progress);
    });
  });

  group('RN-34 and RN-35 LocalSyncQueue', () {
    test('starts with nothing pending', () async {
      expect(await LocalSyncQueue(db).pending(), isNull);
    });

    test('keeps one merged snapshot', () async {
      final queue = LocalSyncQueue(db);
      await queue.enqueue(completed('l1', 7));
      await queue.enqueue(completed('l1', 9));
      await queue.enqueue(completed('l2', 8));

      final pending = await queue.pending();
      expect(pending!.lesson('history', 'l1').best!.correctCount, 9);
      expect(pending.lesson('history', 'l2').completed, isTrue);
    });

    test('markSent empties the queue when nothing new came', () async {
      final queue = LocalSyncQueue(db);
      await queue.enqueue(completed('l1', 9));
      await queue.markSent((await queue.pending())!);

      expect(await queue.pending(), isNull);
    });

    test('markSent keeps what was enqueued after the send', () async {
      final queue = LocalSyncQueue(db);
      await queue.enqueue(completed('l1', 9));
      final sent = (await queue.pending())!;
      await queue.enqueue(completed('l2', 8));
      await queue.markSent(sent);

      final pending = await queue.pending();
      expect(pending!.lesson('history', 'l2').completed, isTrue);
    });

    test('survives the app being closed', () async {
      final factory = databaseFactoryMemoryFs;
      await factory.deleteDatabase('queue.db');
      final first = await factory.openDatabase('queue.db');
      await LocalSyncQueue(first).enqueue(completed('l1', 9));
      await first.close();

      final second = await factory.openDatabase('queue.db');
      expect(await LocalSyncQueue(second).pending(), completed('l1', 9));
      await second.close();
    });
  });
}
