import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final sentence = BuildAnswerQuestion(
    id: 'q',
    words: const ['bits', 'o', 'byte', 'tem', 'oito', 'dez'],
    answer: const ['o', 'byte', 'tem', 'oito', 'bits'],
    explanation: 'Um byte tem oito bits.',
  );

  group('RN-15 single choice grading', () {
    test('the correct option is right', () {
      expect(grade(choice('q'), const ChoiceAnswer('a')).isCorrect, isTrue);
    });

    test('another option is wrong', () {
      expect(grade(choice('q'), const ChoiceAnswer('b')).isCorrect, isFalse);
    });

    test('an option that is not in the question is rejected', () {
      expect(
        () => grade(choice('q'), const ChoiceAnswer('z')),
        throwsArgumentError,
      );
    });

    test('an image question is graded the same way', () {
      final question = choice('q', type: QuestionType.singleChoiceImage);

      expect(grade(question, const ChoiceAnswer('a')).isCorrect, isTrue);
    });
  });

  group('RN-16 build answer grading checks words and order', () {
    test('same words in the same order are right', () {
      final result = grade(
        sentence,
        const WordsAnswer(['o', 'byte', 'tem', 'oito', 'bits']),
      );

      expect(result.isCorrect, isTrue);
    });

    test('same words in another order are wrong', () {
      final result = grade(
        sentence,
        const WordsAnswer(['o', 'byte', 'tem', 'bits', 'oito']),
      );

      expect(result.isCorrect, isFalse);
    });

    test('an extra distractor makes it wrong', () {
      final result = grade(
        sentence,
        const WordsAnswer(['o', 'byte', 'tem', 'oito', 'bits', 'dez']),
      );

      expect(result.isCorrect, isFalse);
    });

    test('a missing word makes it wrong', () {
      final result = grade(
        sentence,
        const WordsAnswer(['o', 'byte', 'tem', 'oito']),
      );

      expect(result.isCorrect, isFalse);
    });

    test('a word that is not offered is rejected', () {
      expect(
        () => grade(sentence, const WordsAnswer(['o', 'kilobyte'])),
        throwsArgumentError,
      );
    });
  });

  group('RN-17 no partial credit', () {
    test('four of five words in place is simply wrong', () {
      final result = grade(
        sentence,
        const WordsAnswer(['o', 'byte', 'tem', 'oito', 'dez']),
      );

      expect(result.isCorrect, isFalse);
    });
  });

  group('RN-18 empty answers cannot be sent', () {
    test('an empty word list is rejected', () {
      expect(
        () => grade(sentence, const WordsAnswer([])),
        throwsA(isA<EmptyAnswerException>()),
      );
    });

    test('an empty option id is rejected', () {
      expect(
        () => grade(choice('q'), const ChoiceAnswer('')),
        throwsA(isA<EmptyAnswerException>()),
      );
    });

    test('an answer of the wrong kind is rejected', () {
      expect(
        () => grade(choice('q'), const WordsAnswer(['a'])),
        throwsArgumentError,
      );
      expect(
        () => grade(sentence, const ChoiceAnswer('a')),
        throwsArgumentError,
      );
    });
  });

  group('RN-19 feedback shows the right answer and the explanation', () {
    test('single choice feedback', () {
      final result = grade(choice('q'), const ChoiceAnswer('b'));

      expect(result.questionId, 'q');
      expect(result.correctAnswer, const ChoiceAnswer('a'));
      expect(result.explanation, 'Explanation of q.');
    });

    test('build answer feedback', () {
      final result = grade(sentence, const WordsAnswer(['o']));

      expect(
        result.correctAnswer,
        const WordsAnswer(['o', 'byte', 'tem', 'oito', 'bits']),
      );
      expect(result.explanation, 'Um byte tem oito bits.');
    });
  });

  group('answer equality', () {
    test('answers compare by value', () {
      expect(
        const WordsAnswer(['a', 'b']),
        isNot(const WordsAnswer(['b', 'a'])),
      );
      expect(
        const WordsAnswer(['a']).hashCode,
        const WordsAnswer(['a']).hashCode,
      );
      expect(
        const ChoiceAnswer('a').hashCode,
        const ChoiceAnswer('a').hashCode,
      );
      expect(const ChoiceAnswer('a'), isNot(const WordsAnswer(['a'])));
    });
  });
}
