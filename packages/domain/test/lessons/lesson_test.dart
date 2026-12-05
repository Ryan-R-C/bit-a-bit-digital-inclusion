import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  group('RN-05 a lesson has questions', () {
    test('rejects a lesson without questions', () {
      expect(() => Lesson(id: 'l', questions: const []), throwsArgumentError);
    });

    test('rejects repeated question ids', () {
      expect(
        () => Lesson(id: 'l', questions: [choice('q'), choice('q')]),
        throwsArgumentError,
      );
    });

    test('rejects an empty id', () {
      expect(
        () => Lesson(id: '', questions: [choice('q')]),
        throwsArgumentError,
      );
    });
  });

  group('RN-27 a module keeps its lessons in order', () {
    test('lessons stay in the given order', () {
      final history = module('history', ['l1', 'l2', 'l3']);

      expect(history.indexOfLesson('l2'), 1);
      expect(history.indexOfLesson('zzz'), -1);
    });

    test('rejects a module without lessons', () {
      expect(() => Module(id: 'm', lessons: const []), throwsArgumentError);
    });

    test('rejects repeated lesson ids', () {
      expect(
        () => Module(id: 'm', lessons: [lesson('l'), lesson('l')]),
        throwsArgumentError,
      );
    });

    test('rejects an empty id', () {
      expect(() => Module(id: '', lessons: [lesson('l')]), throwsArgumentError);
    });
  });
}
