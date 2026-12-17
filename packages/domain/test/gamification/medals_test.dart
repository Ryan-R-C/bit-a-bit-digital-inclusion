import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final history = module('history', ['l1', 'l2'], questionsPerLesson: 4);
  final internet = module('internet', ['i1'], questionsPerLesson: 4);
  final modules = [history, internet];

  StudentProgress attempt(
    StudentProgress progress,
    Module module,
    int index,
    int correct,
  ) =>
      progress.recordAttempt(
        module.id,
        finishAttempt(module.lessons[index], correct),
        rules,
      );

  group('RN-30 medals are clear and predictable', () {
    test('every medal can be listed before it is earned', () {
      expect(availableMedals(modules), {
        const ModuleCompletedMedal('history'),
        const ModuleCompletedMedal('internet'),
        const PerfectLessonMedal(),
        const FullNarrationMedal(),
      });
    });

    test('no medal at the start', () {
      expect(earnedMedals(StudentProgress.empty, modules), isEmpty);
    });

    test('one medal per completed module', () {
      var progress = attempt(StudentProgress.empty, history, 0, 3);
      expect(earnedMedals(progress, modules), isEmpty);

      progress = attempt(progress, history, 1, 3);
      expect(earnedMedals(progress, modules), {
        const ModuleCompletedMedal('history'),
      });
    });

    test('100% in a lesson in any attempt, not only the first', () {
      var progress = attempt(StudentProgress.empty, internet, 0, 1);
      progress = attempt(progress, internet, 0, 2);
      expect(
        earnedMedals(progress, modules),
        isNot(contains(const PerfectLessonMedal())),
      );

      progress = attempt(progress, internet, 0, 4);
      expect(
        earnedMedals(progress, modules),
        contains(const PerfectLessonMedal()),
      );
    });

    test('narration listened to the end of a lesson', () {
      final progress = StudentProgress.empty.recordNarrationCompleted(
        'history',
        'l1',
      );

      expect(earnedMedals(progress, modules), {const FullNarrationMedal()});
    });

    test('a worse attempt never takes a medal away (RN-25)', () {
      var progress = attempt(StudentProgress.empty, internet, 0, 4);
      progress = attempt(progress, internet, 0, 0);

      expect(earnedMedals(progress, modules), {
        const ModuleCompletedMedal('internet'),
        const PerfectLessonMedal(),
      });
    });

    test('a module medal stays after an update adds a lesson', () {
      var progress = attempt(StudentProgress.empty, internet, 0, 4);
      progress = progress.keepMedals(modules);

      final updated = module('internet', ['i1', 'i2'], questionsPerLesson: 4);
      expect(
        earnedMedals(progress, [history, updated]),
        contains(const ModuleCompletedMedal('internet')),
      );
    });

    test('medals compare by value', () {
      expect(
        const ModuleCompletedMedal('a').hashCode,
        const ModuleCompletedMedal('a').hashCode,
      );
      expect(
        const ModuleCompletedMedal('a'),
        isNot(const ModuleCompletedMedal('b')),
      );
      expect(
        const PerfectLessonMedal().hashCode,
        const PerfectLessonMedal().hashCode,
      );
      expect(const FullNarrationMedal(), isNot(const PerfectLessonMedal()));
    });
  });
}
