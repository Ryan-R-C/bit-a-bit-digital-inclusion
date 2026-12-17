import 'answer.dart';
import 'question.dart';

/// Thrown when the student tries to send an empty answer (RN-18).
final class EmptyAnswerException implements Exception {
  const EmptyAnswerException(this.questionId);

  final String questionId;

  @override
  String toString() => 'EmptyAnswerException: question $questionId';
}

/// The result of one answer: right or wrong, with no partial credit
/// (RN-17), plus the right answer and the explanation (RN-19).
final class Grade {
  const Grade({
    required this.questionId,
    required this.isCorrect,
    required this.correctAnswer,
    required this.explanation,
  });

  final String questionId;
  final bool isCorrect;
  final Answer correctAnswer;
  final String explanation;
}

/// Grades [answer] for [question]. Each call stands alone, so a result is
/// never carried over from the previous question (RN-18).
Grade grade(Question question, Answer answer) {
  final isCorrect = switch ((question, answer)) {
    (SingleChoiceQuestion q, ChoiceAnswer a) => _gradeChoice(q, a),
    (BuildAnswerQuestion q, WordsAnswer a) => _gradeWords(q, a),
    _ => throw ArgumentError(
        'Answer ${answer.runtimeType} does not fit question ${question.id}.',
      ),
  };
  return Grade(
    questionId: question.id,
    isCorrect: isCorrect,
    correctAnswer: question.correctAnswer,
    explanation: question.explanation,
  );
}

bool _gradeChoice(SingleChoiceQuestion question, ChoiceAnswer answer) {
  if (answer.optionId.isEmpty) throw EmptyAnswerException(question.id);
  if (!question.hasOption(answer.optionId)) {
    throw ArgumentError('Option ${answer.optionId} is not in ${question.id}.');
  }
  return question.correctOption.id == answer.optionId;
}

bool _gradeWords(BuildAnswerQuestion question, WordsAnswer answer) {
  if (answer.words.isEmpty) throw EmptyAnswerException(question.id);
  if (!question.usesOfferedWords(answer.words)) {
    throw ArgumentError('Answer uses words not offered in ${question.id}.');
  }
  return answer == question.correctAnswer;
}
