import '../rules/game_rules.dart';

/// Right answers out of the questions of one attempt.
final class LessonScore {
  LessonScore({required this.correctCount, required this.questionCount}) {
    if (questionCount <= 0) {
      throw ArgumentError.value(questionCount, 'questionCount', 'positive');
    }
    if (correctCount < 0 || correctCount > questionCount) {
      throw ArgumentError.value(correctCount, 'correctCount', 'out of range');
    }
  }

  final int correctCount;
  final int questionCount;

  /// Whether it reaches the passing percentage (RN-22). Compared in
  /// integers, so 7 of 10 at 70% never fails by rounding.
  bool passes(GameRules rules) =>
      correctCount * 100 >= questionCount * rules.passingPercent;

  bool get isPerfect => correctCount == questionCount;

  /// Higher percentage wins; on a tie, more right answers (RN-24).
  bool isBetterThan(LessonScore other) {
    final mine = correctCount * other.questionCount;
    final theirs = other.correctCount * questionCount;
    if (mine != theirs) return mine > theirs;
    return correctCount > other.correctCount;
  }

  @override
  bool operator ==(Object other) =>
      other is LessonScore &&
      other.correctCount == correctCount &&
      other.questionCount == questionCount;

  @override
  int get hashCode => Object.hash(correctCount, questionCount);

  @override
  String toString() => 'LessonScore($correctCount/$questionCount)';
}
