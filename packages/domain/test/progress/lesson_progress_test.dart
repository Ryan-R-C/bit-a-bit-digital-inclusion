import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

LessonScore score(int correct, [int total = 10]) =>
    LessonScore(correctCount: correct, questionCount: total);

void main() {
  const empty = LessonProgress(moduleId: 'm', lessonId: 'l1');

  group('RN-22 a lesson is completed with at least 70% right', () {
    test('7 of 10 completes', () {
      expect(empty.recordAttempt(score(7), rules).completed, isTrue);
    });

    test('4 of 6 (66.7%) does not complete', () {
      expect(empty.recordAttempt(score(4, 6), rules).completed, isFalse);
    });

    test('5 of 6 completes', () {
      expect(empty.recordAttempt(score(5, 6), rules).completed, isTrue);
    });

    test('6 of 10 does not complete', () {
      expect(empty.recordAttempt(score(6), rules).completed, isFalse);
    });

    test('a lesson never attempted is not completed', () {
      expect(empty.completed, isFalse);
      expect(empty.best, isNull);
    });
  });

  group('RN-23 a lesson can be redone any number of times', () {
    test('completed or not, a new attempt is accepted', () {
      var progress = empty;
      for (final correct in [2, 9, 3, 10, 1]) {
        progress = progress.recordAttempt(score(correct), rules);
      }

      expect(progress.best, score(10));
      expect(progress.completed, isTrue);
    });
  });

  group('RN-24 the best attempt is kept', () {
    test('a better attempt replaces the best', () {
      final progress = empty
          .recordAttempt(score(5), rules)
          .recordAttempt(score(8), rules);

      expect(progress.best, score(8));
    });

    test('a worse attempt keeps the best', () {
      final progress = empty
          .recordAttempt(score(8), rules)
          .recordAttempt(score(5), rules);

      expect(progress.best, score(8));
    });

    test('a completed lesson stays completed after a worse attempt', () {
      final progress = empty
          .recordAttempt(score(7), rules)
          .recordAttempt(score(0), rules);

      expect(progress.completed, isTrue);
    });

    test('higher percentage wins even with fewer right answers', () {
      expect(score(5, 5).isBetterThan(score(8)), isTrue);
      expect(score(8).isBetterThan(score(5, 5)), isFalse);
    });

    test('on a percentage tie, more right answers win', () {
      expect(score(10, 20).isBetterThan(score(5)), isTrue);
      expect(score(5).isBetterThan(score(10, 20)), isFalse);
    });

    test('an equal score is not better', () {
      expect(score(7).isBetterThan(score(7)), isFalse);
    });

    test('a score outside the range is rejected', () {
      expect(() => score(11), throwsArgumentError);
      expect(() => score(-1), throwsArgumentError);
      expect(() => score(0, 0), throwsArgumentError);
    });
  });

  group('RN-25 a worse attempt changes nothing', () {
    test('the progress is equal to the one before it', () {
      final before = empty.recordAttempt(score(9), rules);
      final after = before.recordAttempt(score(2), rules);

      expect(after, before);
      expect(after.hashCode, before.hashCode);
    });
  });

  group('RN-30 narration listened to the end', () {
    test('is recorded for the lesson', () {
      final progress = empty.recordNarrationCompleted();

      expect(progress.narrationCompleted, isTrue);
      expect(progress.completed, isFalse);
    });
  });
}
