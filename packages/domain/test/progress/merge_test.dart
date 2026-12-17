import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final history = module('history', ['l1', 'l2'], questionsPerLesson: 10);
  final l1 = history.lessons[0];
  final l2 = history.lessons[1];

  StudentProgress record(
    StudentProgress progress,
    Lesson lesson,
    int correct,
  ) =>
      progress.recordAttempt('history', finishAttempt(lesson, correct), rules);

  group('RN-35 the greater progress wins, lesson by lesson', () {
    test('a lesson is completed if it is completed on either side', () {
      final device = record(StudentProgress.empty, l1, 9);
      final server = record(StudentProgress.empty, l2, 8);

      final merged = device.merge(server);
      expect(merged.lesson('history', 'l1').completed, isTrue);
      expect(merged.lesson('history', 'l2').completed, isTrue);
    });

    test('the best attempt of the two sides is kept', () {
      final device = record(StudentProgress.empty, l1, 7);
      final server = record(StudentProgress.empty, l1, 9);

      expect(
        device.merge(server).lesson('history', 'l1').best?.correctCount,
        9,
      );
      expect(
        server.merge(device).lesson('history', 'l1').best?.correctCount,
        9,
      );
    });

    test('RN-28 the most right answers of the two sides is kept', () {
      final device = record(StudentProgress.empty, l1, 8);
      final server = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(lesson('l1', count: 5), 5),
        rules,
      );

      for (final merged in [device.merge(server), server.merge(device)]) {
        expect(merged.lesson('history', 'l1').maxCorrectCount, 8);
        expect(merged.lesson('history', 'l1').best?.questionCount, 5);
      }
    });

    test(
      'completion survives even if the best score is below the threshold',
      () {
        const completedEarlier = LessonProgress(
          moduleId: 'history',
          lessonId: 'l1',
          completed: true,
        );
        final failing = const LessonProgress(
          moduleId: 'history',
          lessonId: 'l1',
        ).recordAttempt(LessonScore(correctCount: 2, questionCount: 10), rules);

        final merged = completedEarlier.merge(failing);
        expect(merged.completed, isTrue);
        expect(merged.best?.correctCount, 2);
      },
    );

    test('narration and medals are never lost', () {
      final device = StudentProgress.empty.recordNarrationCompleted(
        'history',
        'l1',
      );
      final server = record(
        StudentProgress.empty,
        l1,
        10,
      ).keepMedals([history]);

      final merged = device.merge(server);
      expect(merged.lesson('history', 'l1').narrationCompleted, isTrue);
      expect(merged.keptMedals, server.keptMedals);
    });

    test('points are recomputed from the merged result and never go back', () {
      final device = record(record(StudentProgress.empty, l1, 10), l2, 7);
      final server = record(StudentProgress.empty, l1, 8);

      final merged = device.merge(server);
      expect(totalPoints(merged, rules), 20 + 17);
      expect(
        totalPoints(merged, rules),
        greaterThanOrEqualTo(totalPoints(device, rules)),
      );
    });

    test('merging is commutative, associative and idempotent', () {
      final a = record(StudentProgress.empty, l1, 7);
      final b = record(
        record(StudentProgress.empty, l1, 9),
        l2,
        3,
      ).recordNarrationCompleted('history', 'l2');
      final c = record(StudentProgress.empty, l2, 10);

      expect(a.merge(b), b.merge(a));
      expect(a.merge(b).merge(c), a.merge(b.merge(c)));
      expect(b.merge(b), b);
      expect(a.merge(b).hashCode, b.merge(a).hashCode);
    });

    test('lessons of different modules are merged apart', () {
      final device = record(StudentProgress.empty, l1, 10);
      final server = StudentProgress.empty.recordAttempt(
        'internet',
        finishAttempt(lesson('l1'), 2),
        rules,
      );

      final merged = device.merge(server);
      expect(merged.lesson('history', 'l1').completed, isTrue);
      expect(merged.lesson('internet', 'l1').completed, isFalse);
      expect(merged.lessons, hasLength(2));
    });

    test('lessons of different ids cannot be merged', () {
      const a = LessonProgress(moduleId: 'm', lessonId: 'a');
      const b = LessonProgress(moduleId: 'm', lessonId: 'b');

      expect(() => a.merge(b), throwsArgumentError);
    });
  });
}
