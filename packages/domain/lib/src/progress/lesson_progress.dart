import '../rules/game_rules.dart';
import 'lesson_score.dart';

/// What is kept about one lesson of one module.
///
/// Every change only moves forward: completion, the best score and the
/// narration flag never go back (RN-24, RN-25 and RN-35).
final class LessonProgress {
  const LessonProgress({
    required this.moduleId,
    required this.lessonId,
    this.best,
    this.completed = false,
    this.narrationCompleted = false,
  });

  final String moduleId;
  final String lessonId;

  /// The best finished attempt, or null if none was finished (RN-24).
  final LessonScore? best;

  /// Stored on its own, so a lesson stays completed even if the passing
  /// percentage changes later (RN-24).
  final bool completed;

  /// The student listened to the lesson narration to the end (RN-30).
  final bool narrationCompleted;

  bool get hasPerfectScore => best?.isPerfect ?? false;

  /// Records a finished attempt (RN-22 to RN-25).
  LessonProgress recordAttempt(LessonScore score, GameRules rules) {
    final current = best;
    return _copy(
      best: current == null || score.isBetterThan(current) ? score : current,
      completed: completed || score.passes(rules),
    );
  }

  LessonProgress recordNarrationCompleted() => _copy(narrationCompleted: true);

  /// The greater of the two, field by field (RN-35).
  LessonProgress merge(LessonProgress other) {
    if (other.moduleId != moduleId || other.lessonId != lessonId) {
      throw ArgumentError(
        'Cannot merge $moduleId/$lessonId with '
        '${other.moduleId}/${other.lessonId}.',
      );
    }
    final mine = best;
    final theirs = other.best;
    return _copy(
      best: mine == null || (theirs != null && theirs.isBetterThan(mine))
          ? theirs
          : mine,
      completed: completed || other.completed,
      narrationCompleted: narrationCompleted || other.narrationCompleted,
    );
  }

  LessonProgress _copy({
    LessonScore? best,
    bool? completed,
    bool? narrationCompleted,
  }) => LessonProgress(
    moduleId: moduleId,
    lessonId: lessonId,
    best: best ?? this.best,
    completed: completed ?? this.completed,
    narrationCompleted: narrationCompleted ?? this.narrationCompleted,
  );

  @override
  bool operator ==(Object other) =>
      other is LessonProgress &&
      other.moduleId == moduleId &&
      other.lessonId == lessonId &&
      other.best == best &&
      other.completed == completed &&
      other.narrationCompleted == narrationCompleted;

  @override
  int get hashCode =>
      Object.hash(moduleId, lessonId, best, completed, narrationCompleted);

  @override
  String toString() =>
      'LessonProgress($moduleId/$lessonId, best: $best, '
      'completed: $completed, narration: $narrationCompleted)';
}
