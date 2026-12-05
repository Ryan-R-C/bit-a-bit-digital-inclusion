import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  group('RN-21 an attempt answers every question once, start to finish', () {
    test('starts at the first question with an empty score', () {
      final attempt = Attempt.start(lesson('l1', count: 3));

      expect(attempt.currentQuestion?.id, 'l1-q1');
      expect(attempt.correctCount, 0);
      expect(attempt.answeredCount, 0);
      expect(attempt.isFinished, isFalse);
    });

    test('moves to the next question after each answer', () {
      var attempt = Attempt.start(lesson('l1', count: 3));
      (attempt, _) = attempt.answer(const ChoiceAnswer('a'));

      expect(attempt.currentQuestion?.id, 'l1-q2');
      expect(attempt.answeredCount, 1);
    });

    test('has no result before the last answer', () {
      final attempt = Attempt.start(lesson('l1', count: 2));

      expect(() => attempt.result, throwsStateError);
    });

    test('rejects answers after the last question', () {
      var attempt = Attempt.start(lesson('l1', count: 1));
      (attempt, _) = attempt.answer(const ChoiceAnswer('a'));

      expect(attempt.isFinished, isTrue);
      expect(attempt.currentQuestion, isNull);
      expect(() => attempt.answer(const ChoiceAnswer('a')), throwsStateError);
    });

    test('an empty answer does not advance the attempt (RN-18)', () {
      final attempt = Attempt.start(lesson('l1', count: 2));

      expect(
        () => attempt.answer(const ChoiceAnswer('')),
        throwsA(isA<EmptyAnswerException>()),
      );
      expect(attempt.answeredCount, 0);
    });
  });

  group('RN-21 fixes the TCC defects', () {
    test('defect 1: each attempt starts at zero, never mixing lessons', () {
      final first = finishAttempt(lesson('l1', count: 4), 4);
      final second = finishAttempt(lesson('l2', count: 4), 1);

      expect(first.correctCount, 4);
      expect(second.correctCount, 1);
      expect(second.lessonId, 'l2');
    });

    test('defect 2: the last answer is counted', () {
      var attempt = Attempt.start(lesson('l1', count: 3));
      (attempt, _) = attempt.answer(const ChoiceAnswer('b'));
      (attempt, _) = attempt.answer(const ChoiceAnswer('b'));
      (attempt, _) = attempt.answer(const ChoiceAnswer('a'));

      expect(attempt.result.correctCount, 1);
      expect(attempt.result.questionCount, 3);
    });

    test(
      'defect 3: a result is never inherited from the previous question',
      () {
        var attempt = Attempt.start(lesson('l1', count: 2));
        final Grade first;
        final Grade second;
        (attempt, first) = attempt.answer(const ChoiceAnswer('a'));
        (attempt, second) = attempt.answer(const ChoiceAnswer('b'));

        expect(first.isCorrect, isTrue);
        expect(second.isCorrect, isFalse);
        expect(attempt.result.correctCount, 1);
      },
    );
  });
}
