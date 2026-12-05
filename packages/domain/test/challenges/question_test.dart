import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  group('RN-14 question types', () {
    test('there are exactly three question types', () {
      expect(QuestionType.values, hasLength(3));
    });

    test('a single choice question rejects the build answer type', () {
      expect(
        () => choice('q', type: QuestionType.buildAnswer),
        throwsArgumentError,
      );
    });
  });

  group('RN-15 single choice has exactly one correct option', () {
    test('accepts one correct option', () {
      expect(choice('q').correctOption.id, 'a');
    });

    test('rejects no correct option', () {
      expect(() => choice('q', correct: 'z'), throwsArgumentError);
    });

    test('rejects two correct options', () {
      expect(
        () => SingleChoiceQuestion(
          id: 'q',
          type: QuestionType.singleChoiceText,
          options: const [
            ChoiceOption(id: 'a', isCorrect: true),
            ChoiceOption(id: 'b', isCorrect: true),
          ],
          explanation: 'x',
        ),
        throwsArgumentError,
      );
    });

    test('rejects fewer than two options', () {
      expect(() => choice('q', options: const ['a']), throwsArgumentError);
    });

    test('rejects repeated option ids', () {
      expect(() => choice('q', options: const ['a', 'a']), throwsArgumentError);
    });
  });

  group('RN-16 build answer question', () {
    test('rejects an empty answer', () {
      expect(
        () => BuildAnswerQuestion(
          id: 'q',
          words: const ['a'],
          answer: const [],
          explanation: 'x',
        ),
        throwsArgumentError,
      );
    });

    test('rejects an answer that uses words not offered', () {
      expect(
        () => BuildAnswerQuestion(
          id: 'q',
          words: const ['a', 'b'],
          answer: const ['a', 'a'],
          explanation: 'x',
        ),
        throwsArgumentError,
      );
    });

    test('distractors are the offered words left out of the answer', () {
      final question = BuildAnswerQuestion(
        id: 'q',
        words: const ['o', 'byte', 'tem', 'oito', 'bits', 'dez'],
        answer: const ['o', 'byte', 'tem', 'oito', 'bits'],
        explanation: 'x',
      );

      expect(question.type, QuestionType.buildAnswer);
      expect(question.distractors, ['dez']);
    });
  });

  group('RN-19 every question has an explanation', () {
    test('rejects a blank explanation', () {
      expect(
        () => SingleChoiceQuestion(
          id: 'q',
          type: QuestionType.singleChoiceImage,
          options: const [
            ChoiceOption(id: 'a', isCorrect: true),
            ChoiceOption(id: 'b', isCorrect: false),
          ],
          explanation: '  ',
        ),
        throwsArgumentError,
      );
    });
  });
}
