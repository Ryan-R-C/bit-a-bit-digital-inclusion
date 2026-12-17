import 'dart:math';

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
    this._maxCorrectCount = 0,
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

  final int _maxCorrectCount;

  /// The most right answers ever obtained in the lesson, in any attempt
  /// and any version of it. Points use it, so they never drop when a
  /// module update changes the number of questions (RN-28 and RN-29).
  int get maxCorrectCount => max(_maxCorrectCount, best?.correctCount ?? 0);

  bool get hasPerfectScore => best?.isPerfect ?? false;

  /// Records a finished attempt (RN-22 to RN-25).
  LessonProgress recordAttempt(LessonScore score, GameRules rules) {
    final current = best;
    return _copy(
      best: current == null || score.isBetterThan(current) ? score : current,
      completed: completed || score.passes(rules),
      maxCorrectCount: max(maxCorrectCount, score.correctCount),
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
      maxCorrectCount: max(maxCorrectCount, other.maxCorrectCount),
    );
  }

  LessonProgress _copy({
    LessonScore? best,
    bool? completed,
    bool? narrationCompleted,
    int? maxCorrectCount,
  }) =>
      LessonProgress(
        moduleId: moduleId,
        lessonId: lessonId,
        best: best ?? this.best,
        completed: completed ?? this.completed,
        narrationCompleted: narrationCompleted ?? this.narrationCompleted,
        maxCorrectCount: maxCorrectCount ?? this.maxCorrectCount,
      );

  @override
  bool operator ==(Object other) =>
      other is LessonProgress &&
      other.moduleId == moduleId &&
      other.lessonId == lessonId &&
      other.best == best &&
      other.completed == completed &&
      other.narrationCompleted == narrationCompleted &&
      other.maxCorrectCount == maxCorrectCount;

  @override
  int get hashCode => Object.hash(
        moduleId,
        lessonId,
        best,
        completed,
        narrationCompleted,
        maxCorrectCount,
      );

  @override
  String toString() => 'LessonProgress($moduleId/$lessonId, best: $best, '
      'completed: $completed, narration: $narrationCompleted, '
      'maxCorrect: $maxCorrectCount)';
}
