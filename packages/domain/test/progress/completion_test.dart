import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final history = module('history', ['l1', 'l2', 'l3']);
  final internet = module('internet', ['i1', 'i2']);

  StudentProgress complete(
    StudentProgress progress,
    Module module,
    String lessonId,
  ) {
    final target = module.lessons[module.indexOfLesson(lessonId)];
    return progress.recordAttempt(module.id, finishAttempt(target, 10), rules);
  }

  group('RN-26 module progress', () {
    test('is completed lessons over module lessons', () {
      final progress = complete(StudentProgress.empty, history, 'l1');
      final completion = moduleCompletion(history, progress);

      expect(completion.completed, 1);
      expect(completion.total, 3);
      expect(completion.fraction, closeTo(1 / 3, 1e-9));
      expect(completion.isComplete, isFalse);
    });

    test('the module is completed when every lesson is', () {
      var progress = StudentProgress.empty;
      for (final id in ['l1', 'l2', 'l3']) {
        progress = complete(progress, history, id);
      }

      expect(moduleCompletion(history, progress).isComplete, isTrue);
    });

    test('TCC defect 4: redoing lessons never goes past 100%', () {
      var progress = StudentProgress.empty;
      for (var i = 0; i < 5; i++) {
        for (final id in ['l1', 'l2', 'l3']) {
          progress = complete(progress, history, id);
        }
      }

      final completion = moduleCompletion(history, progress);
      expect(completion.completed, 3);
      expect(completion.fraction, 1.0);
    });

    test('lessons of another module do not count', () {
      final progress = complete(StudentProgress.empty, internet, 'i1');

      expect(moduleCompletion(history, progress).completed, 0);
    });

    test('a failed attempt does not count as completed', () {
      final progress = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(history.lessons.first, 6),
        rules,
      );

      expect(moduleCompletion(history, progress).completed, 0);
    });
  });

  group('trail progress', () {
    test('adds the lessons of every module', () {
      var progress = complete(StudentProgress.empty, history, 'l1');
      progress = complete(progress, internet, 'i1');
      progress = complete(progress, internet, 'i2');

      final trail = trailCompletion([history, internet], progress);
      expect(trail.completed, 3);
      expect(trail.total, 5);
      expect(trail.fraction, closeTo(0.6, 1e-9));
    });

    test('an empty trail is at zero', () {
      final trail = trailCompletion(const [], StudentProgress.empty);

      expect(trail.fraction, 0);
      expect(trail.isComplete, isFalse);
    });
  });

  group('RN-27 lessons open in order inside a module', () {
    test('only the first lesson is open at the start', () {
      const progress = StudentProgress.empty;

      expect(isLessonOpen(history, 'l1', progress), isTrue);
      expect(isLessonOpen(history, 'l2', progress), isFalse);
      expect(isLessonOpen(history, 'l3', progress), isFalse);
    });

    test('the next lesson opens when the previous one is completed', () {
      final progress = complete(StudentProgress.empty, history, 'l1');

      expect(isLessonOpen(history, 'l2', progress), isTrue);
      expect(isLessonOpen(history, 'l3', progress), isFalse);
    });

    test('a failed attempt does not open the next lesson', () {
      final progress = StudentProgress.empty.recordAttempt(
        'history',
        finishAttempt(history.lessons.first, 3),
        rules,
      );

      expect(isLessonOpen(history, 'l2', progress), isFalse);
    });

    test('modules are free among themselves', () {
      const progress = StudentProgress.empty;

      expect(isLessonOpen(internet, 'i1', progress), isTrue);
      expect(isLessonOpen(history, 'l1', progress), isTrue);
    });

    test(
      'a completed lesson stays open when an update inserts one before it',
      () {
        final before = module('history', ['l1', 'l2']);
        var progress = complete(StudentProgress.empty, before, 'l1');
        progress = complete(progress, before, 'l2');

        final updated = module('history', ['l1', 'new', 'l2']);
        expect(isLessonOpen(updated, 'new', progress), isTrue);
        expect(isLessonOpen(updated, 'l2', progress), isTrue);
      },
    );

    test('a lesson that is not in the module is never open', () {
      expect(isLessonOpen(history, 'zzz', StudentProgress.empty), isFalse);
    });

    test('the next lesson is the first one not completed', () {
      expect(nextLesson(history, StudentProgress.empty)?.id, 'l1');

      var progress = complete(StudentProgress.empty, history, 'l1');
      expect(nextLesson(history, progress)?.id, 'l2');

      progress = complete(progress, history, 'l2');
      progress = complete(progress, history, 'l3');
      expect(nextLesson(history, progress), isNull);
    });
  });
}
