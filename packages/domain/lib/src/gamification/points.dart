import '../progress/student_progress.dart';
import '../rules/game_rules.dart';

/// Points of the student, computed from the progress (RN-28 and RN-35):
/// each completed lesson is worth a fixed amount plus a bonus per right
/// answer of its best attempt. Repeating a lesson adds nothing.
int totalPoints(StudentProgress progress, GameRules rules) {
  var points = 0;
  for (final lesson in progress.lessons) {
    if (!lesson.completed) continue;
    points +=
        rules.pointsPerCompletedLesson +
        (lesson.best?.correctCount ?? 0) * rules.pointsPerCorrectAnswer;
  }
  return points;
}

/// The level for [points], starting at level 1 (RN-29).
int levelFor(int points, GameRules rules) {
  if (points < 0) throw ArgumentError.value(points, 'points', 'negative');
  return 1 + points ~/ rules.pointsPerLevel;
}
