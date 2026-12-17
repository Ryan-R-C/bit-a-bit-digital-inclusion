import '../challenges/attempt.dart';
import '../gamification/medals.dart';
import '../lessons/lesson.dart';
import '../rules/game_rules.dart';
import 'lesson_progress.dart';

/// The whole progress of one student, lesson by lesson.
///
/// Immutable. Lessons are keyed by module and lesson id, because a lesson
/// id is only unique inside its module.
final class StudentProgress {
  StudentProgress({
    Iterable<LessonProgress> lessons = const [],
    Set<Medal> keptMedals = const {},
  })  : _lessons = Map.unmodifiable({
          for (final lesson in lessons)
            (lesson.moduleId, lesson.lessonId): lesson,
        }),
        keptMedals = Set.unmodifiable(keptMedals);

  const StudentProgress._empty()
      : _lessons = const {},
        keptMedals = const {};

  static const empty = StudentProgress._empty();

  final Map<(String, String), LessonProgress> _lessons;

  /// Medals that must stay even if a module update would undo them, such
  /// as a new lesson added to a completed module (RN-35).
  final Set<Medal> keptMedals;

  Iterable<LessonProgress> get lessons => _lessons.values;

  LessonProgress lesson(String moduleId, String lessonId) =>
      _lessons[(moduleId, lessonId)] ??
      LessonProgress(moduleId: moduleId, lessonId: lessonId);

  StudentProgress recordAttempt(
    String moduleId,
    AttemptResult result,
    GameRules rules,
  ) =>
      _with(
        lesson(moduleId, result.lessonId).recordAttempt(result.score, rules),
      );

  StudentProgress recordNarrationCompleted(String moduleId, String lessonId) =>
      _with(lesson(moduleId, lessonId).recordNarrationCompleted());

  /// Keeps every medal earned so far with [modules], so it is never lost.
  StudentProgress keepMedals(List<Module> modules) => StudentProgress(
        lessons: lessons,
        keptMedals: earnedMedals(this, modules),
      );

  /// The greater progress, lesson by lesson (RN-35). Commutative,
  /// associative and idempotent, so the sync queue can merge freely.
  StudentProgress merge(StudentProgress other) {
    final merged = {..._lessons};
    other._lessons.forEach((key, theirs) {
      final mine = merged[key];
      merged[key] = mine == null ? theirs : mine.merge(theirs);
    });
    return StudentProgress(
      lessons: merged.values,
      keptMedals: {...keptMedals, ...other.keptMedals},
    );
  }

  StudentProgress _with(LessonProgress lesson) => StudentProgress(
        lessons: [
          ..._lessons.values.where(
            (other) =>
                other.moduleId != lesson.moduleId ||
                other.lessonId != lesson.lessonId,
          ),
          lesson,
        ],
        keptMedals: keptMedals,
      );

  @override
  bool operator ==(Object other) {
    if (other is! StudentProgress ||
        other._lessons.length != _lessons.length ||
        other.keptMedals.length != keptMedals.length ||
        !other.keptMedals.containsAll(keptMedals)) {
      return false;
    }
    for (final entry in _lessons.entries) {
      if (other._lessons[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(_lessons.values),
        Object.hashAllUnordered(keptMedals),
      );
}
