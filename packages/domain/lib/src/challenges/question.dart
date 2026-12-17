import 'answer.dart';

/// The three question types (RN-14).
enum QuestionType { singleChoiceText, singleChoiceImage, buildAnswer }

/// A question as the rules see it. Prompt texts and images stay in the
/// content package; the domain only needs what grading needs.
sealed class Question {
  Question({required this.id, required this.explanation}) {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'must not be empty');
    if (explanation.trim().isEmpty) {
      throw ArgumentError.value(explanation, 'explanation', 'RN-19: required');
    }
  }

  final String id;

  /// Shown after a wrong answer (RN-19).
  final String explanation;

  QuestionType get type;

  /// The right answer, shown after a wrong one (RN-19).
  Answer get correctAnswer;
}

/// One option of a single choice question.
final class ChoiceOption {
  const ChoiceOption({required this.id, required this.isCorrect});

  final String id;
  final bool isCorrect;
}

/// Single choice with text or with images (RN-15).
final class SingleChoiceQuestion extends Question {
  SingleChoiceQuestion({
    required super.id,
    required this.type,
    required List<ChoiceOption> options,
    required super.explanation,
  }) : options = List.unmodifiable(options) {
    if (type == QuestionType.buildAnswer) {
      throw ArgumentError.value(type, 'type', 'not a single choice type');
    }
    if (options.length < 2) {
      throw ArgumentError.value(options.length, 'options', 'at least two');
    }
    if (options.map((option) => option.id).toSet().length != options.length) {
      throw ArgumentError('Question $id has repeated option ids.');
    }
    if (options.where((option) => option.isCorrect).length != 1) {
      throw ArgumentError(
        'RN-15: question $id needs exactly one correct option.',
      );
    }
  }

  @override
  final QuestionType type;

  final List<ChoiceOption> options;

  ChoiceOption get correctOption =>
      options.firstWhere((option) => option.isCorrect);

  bool hasOption(String optionId) =>
      options.any((option) => option.id == optionId);

  @override
  ChoiceAnswer get correctAnswer => ChoiceAnswer(correctOption.id);
}

/// Build the answer from offered words, in order (RN-16).
final class BuildAnswerQuestion extends Question {
  BuildAnswerQuestion({
    required super.id,
    required List<String> words,
    required List<String> answer,
    required super.explanation,
  })  : words = List.unmodifiable(words),
        answer = List.unmodifiable(answer) {
    if (answer.isEmpty) {
      throw ArgumentError('Question $id has an empty answer.');
    }
    if (!usesOfferedWords(answer)) {
      throw ArgumentError('Question $id answer uses words not offered.');
    }
  }

  /// Every word offered to the student, distractors included.
  final List<String> words;

  /// The right words in the right order.
  final List<String> answer;

  @override
  QuestionType get type => QuestionType.buildAnswer;

  @override
  WordsAnswer get correctAnswer => WordsAnswer(answer);

  /// Offered words that are not part of the answer.
  List<String> get distractors {
    final remaining = [...words];
    for (final word in answer) {
      remaining.remove(word);
    }
    return remaining;
  }

  /// Whether [chosen] only uses offered words, each at most as often as it
  /// is offered.
  bool usesOfferedWords(List<String> chosen) {
    final remaining = [...words];
    for (final word in chosen) {
      if (!remaining.remove(word)) return false;
    }
    return true;
  }
}
