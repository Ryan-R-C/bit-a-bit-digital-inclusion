import 'package:domain/domain.dart';

/// Rules from RN-22, RN-28 and RN-29, as approved on 05/12/2026.
const rules = GameRules(
  passingPercent: 70,
  pointsPerCompletedLesson: 10,
  pointsPerCorrectAnswer: 1,
  pointsPerLevel: 50,
);

SingleChoiceQuestion choice(
  String id, {
  String correct = 'a',
  List<String> options = const ['a', 'b', 'c'],
  QuestionType type = QuestionType.singleChoiceText,
}) =>
    SingleChoiceQuestion(
      id: id,
      type: type,
      options: [
        for (final option in options)
          ChoiceOption(id: option, isCorrect: option == correct),
      ],
      explanation: 'Explanation of $id.',
    );

/// A lesson with [count] single choice questions whose correct option is 'a'.
Lesson lesson(String id, {int count = 10}) => Lesson(
      id: id,
      questions: [for (var i = 1; i <= count; i++) choice('$id-q$i')],
    );

Module module(
  String id,
  List<String> lessonIds, {
  int questionsPerLesson = 10,
}) =>
    Module(
      id: id,
      lessons: [
        for (final lessonId in lessonIds)
          lesson(lessonId, count: questionsPerLesson),
      ],
    );

/// Finishes an attempt on [lesson] with exactly [correct] right answers.
AttemptResult finishAttempt(Lesson lesson, int correct) {
  var attempt = Attempt.start(lesson);
  for (var i = 0; i < lesson.questions.length; i++) {
    final answer = ChoiceAnswer(i < correct ? 'a' : 'b');
    (attempt, _) = attempt.answer(answer);
  }
  return attempt.result;
}
