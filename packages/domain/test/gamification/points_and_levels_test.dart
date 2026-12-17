import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final history = module('history', ['l1', 'l2']);
  final l1 = history.lessons[0];
  final l2 = history.lessons[1];

  group('RN-28 points per completed lesson', () {
    test('a completed lesson is worth 10 plus 1 per right answer', () {
      final progress = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(l1, 8),
        rules,
      );

      expect(totalPoints(progress, rules), 18);
    });

    test('a lesson that is not completed is worth nothing', () {
      final progress = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(l1, 6),
        rules,
      );

      expect(totalPoints(progress, rules), 0);
    });

    test('repeating a lesson does not add points', () {
      var progress = StudentProgress.empty;
      for (var i = 0; i < 4; i++) {
        progress = progress.recordAttempt(
          'history',
          finishAttempt(l1, 8),
          rules,
        );
      }

      expect(totalPoints(progress, rules), 18);
    });

    test('a better attempt adds only the difference', () {
      final progress = StudentProgress.empty
          .recordAttempt('history', finishAttempt(l1, 7), rules)
          .recordAttempt('history', finishAttempt(l1, 10), rules);

      expect(totalPoints(progress, rules), 20);
    });

    test('points add up across lessons', () {
      final progress = StudentProgress.empty
          .recordAttempt('history', finishAttempt(l1, 10), rules)
          .recordAttempt('history', finishAttempt(l2, 7), rules);

      expect(totalPoints(progress, rules), 37);
    });
  });

  group('RN-28 and RN-29 points use the most right answers ever', () {
    test('a module update that shortens a lesson does not lower points', () {
      final before = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(l1, 8),
        rules,
      );
      final shorter = lesson('l1', count: 5);
      final after = before.recordAttempt(
        'history',
        finishAttempt(shorter, 5),
        rules,
      );

      expect(after.lesson('history', 'l1').best!.correctCount, 5);
      expect(after.lesson('history', 'l1').maxCorrectCount, 8);
      expect(totalPoints(after, rules), 18);
    });

    test('more right answers in a longer version add points', () {
      final before = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(lesson('l1', count: 5), 5),
        rules,
      );
      final after = before.recordAttempt(
        'history',
        finishAttempt(l1, 9),
        rules,
      );

      expect(totalPoints(after, rules), 19);
    });

    test('the level never drops after a module update', () {
      var progress = StudentProgress.empty;
      for (final id in ['a', 'b', 'c', 'd']) {
        progress = progress.recordAttempt(
          'history',
          finishAttempt(lesson(id), 10),
          rules,
        );
      }
      final level = levelFor(totalPoints(progress, rules), rules);
      for (final id in ['a', 'b', 'c', 'd']) {
        progress = progress.recordAttempt(
          'history',
          finishAttempt(lesson(id, count: 3), 3),
          rules,
        );
      }

      expect(levelFor(totalPoints(progress, rules), rules), level);
    });
  });

  group('RN-25 mistakes never take points away', () {
    test('a worse attempt keeps the points', () {
      final progress = StudentProgress.empty
          .recordAttempt('history', finishAttempt(l1, 10), rules)
          .recordAttempt('history', finishAttempt(l1, 0), rules);

      expect(totalPoints(progress, rules), 20);
    });
  });

  group('RN-29 one level every 50 points, starting at level 1', () {
    test('0 to 49 points is level 1', () {
      expect(levelFor(0, rules), 1);
      expect(levelFor(49, rules), 1);
    });

    test('50 to 99 points is level 2', () {
      expect(levelFor(50, rules), 2);
      expect(levelFor(99, rules), 2);
    });

    test('the step comes from the rules, not from code', () {
      final other = GameRules.checked(
        passingPercent: 70,
        pointsPerCompletedLesson: 10,
        pointsPerCorrectAnswer: 1,
        pointsPerLevel: 20,
      );

      expect(levelFor(40, other), 3);
    });

    test('negative points are rejected', () {
      expect(() => levelFor(-1, rules), throwsArgumentError);
    });

    test('a worse attempt never lowers the level', () {
      final best = StudentProgress.empty
          .recordAttempt('history', finishAttempt(l1, 10), rules)
          .recordAttempt('history', finishAttempt(l2, 10), rules);
      final after = best.recordAttempt('history', finishAttempt(l1, 0), rules);

      expect(levelFor(totalPoints(best, rules), rules), 1);
      expect(
        levelFor(totalPoints(after, rules), rules),
        levelFor(totalPoints(best, rules), rules),
      );
    });
  });

  group('game rules from data', () {
    test('out of range values are rejected', () {
      GameRules make({
        int passing = 70,
        int lesson = 10,
        int answer = 1,
        int level = 50,
      }) =>
          GameRules.checked(
            passingPercent: passing,
            pointsPerCompletedLesson: lesson,
            pointsPerCorrectAnswer: answer,
            pointsPerLevel: level,
          );

      expect(make, returnsNormally);
      expect(() => make(passing: 0), throwsArgumentError);
      expect(() => make(passing: 101), throwsArgumentError);
      expect(() => make(lesson: -1), throwsArgumentError);
      expect(() => make(answer: -1), throwsArgumentError);
      expect(() => make(level: 0), throwsArgumentError);
    });
  });
}
