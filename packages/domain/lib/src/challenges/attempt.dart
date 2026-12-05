import '../lessons/lesson.dart';
import '../progress/lesson_score.dart';
import 'answer.dart';
import 'grading.dart';
import 'question.dart';

/// One pass through a lesson, answering each question once (RN-21).
///
/// Immutable: [answer] returns the next state. An attempt left unfinished
/// is simply dropped; it never counts and never penalizes the student.
final class Attempt {
  const Attempt._(this.lesson, this.grades);

  /// A new attempt always starts with an empty score (TCC defect 1).
  factory Attempt.start(Lesson lesson) => Attempt._(lesson, const []);

  final Lesson lesson;

  /// Grades of the questions answered so far, in order.
  final List<Grade> grades;

  int get answeredCount => grades.length;

  int get correctCount => grades.where((grade) => grade.isCorrect).length;

  bool get isFinished => answeredCount == lesson.questions.length;

  Question? get currentQuestion =>
      isFinished ? null : lesson.questions[answeredCount];

  /// Grades [answer] for the current question and moves on.
  (Attempt, Grade) answer(Answer answer) {
    final question = currentQuestion;
    if (question == null) {
      throw StateError('Attempt on ${lesson.id} is already finished.');
    }
    final result = grade(question, answer);
    return (Attempt._(lesson, List.unmodifiable([...grades, result])), result);
  }

  /// The score, counting every answer including the last (TCC defect 2).
  AttemptResult get result {
    if (!isFinished) {
      throw StateError('Attempt on ${lesson.id} is not finished.');
    }
    return AttemptResult(
      lessonId: lesson.id,
      score: LessonScore(
        correctCount: correctCount,
        questionCount: lesson.questions.length,
      ),
    );
  }
}

/// The score of a finished attempt.
final class AttemptResult {
  const AttemptResult({required this.lessonId, required this.score});

  final String lessonId;
  final LessonScore score;

  int get correctCount => score.correctCount;
  int get questionCount => score.questionCount;
}
