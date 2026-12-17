import '../lessons/lesson.dart';
import '../progress/completion.dart';
import '../progress/student_progress.dart';

/// The three kinds of medal (RN-30). None is random, and each one can be
/// shown before it is earned.
sealed class Medal {
  const Medal();
}

/// One per completed module.
final class ModuleCompletedMedal extends Medal {
  const ModuleCompletedMedal(this.moduleId);

  final String moduleId;

  @override
  bool operator ==(Object other) =>
      other is ModuleCompletedMedal && other.moduleId == moduleId;

  @override
  int get hashCode => Object.hash(ModuleCompletedMedal, moduleId);

  @override
  String toString() => 'ModuleCompletedMedal($moduleId)';
}

/// 100% right in a lesson, in any attempt.
final class PerfectLessonMedal extends Medal {
  const PerfectLessonMedal();

  @override
  bool operator ==(Object other) => other is PerfectLessonMedal;

  @override
  int get hashCode => (PerfectLessonMedal).hashCode;
}

/// The narration of a whole lesson listened to the end.
final class FullNarrationMedal extends Medal {
  const FullNarrationMedal();

  @override
  bool operator ==(Object other) => other is FullNarrationMedal;

  @override
  int get hashCode => (FullNarrationMedal).hashCode;
}

/// Every medal that can be earned with [modules].
Set<Medal> availableMedals(List<Module> modules) => {
      for (final module in modules) ModuleCompletedMedal(module.id),
      const PerfectLessonMedal(),
      const FullNarrationMedal(),
    };

/// Medals earned, recomputed from the progress plus the medals already
/// kept, so none is ever lost (RN-25 and RN-35).
Set<Medal> earnedMedals(StudentProgress progress, List<Module> modules) => {
      ...progress.keptMedals,
      for (final module in modules)
        if (moduleCompletion(module, progress).isComplete)
          ModuleCompletedMedal(module.id),
      if (progress.lessons.any((lesson) => lesson.hasPerfectScore))
        const PerfectLessonMedal(),
      if (progress.lessons.any((lesson) => lesson.narrationCompleted))
        const FullNarrationMedal(),
    };
