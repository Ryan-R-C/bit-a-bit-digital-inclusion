import '../lessons/lesson.dart';
import 'student_progress.dart';

/// Completed lessons out of the lessons that exist.
final class Completion {
  const Completion({required this.completed, required this.total});

  final int completed;
  final int total;

  /// Never above 1, because only existing lessons are counted (RN-26).
  double get fraction => total == 0 ? 0 : completed / total;

  bool get isComplete => total > 0 && completed == total;
}

/// Progress of one module (RN-26). Only the module's current lessons
/// count, so redoing lessons never goes past 100% (TCC defect 4).
Completion moduleCompletion(Module module, StudentProgress progress) =>
    Completion(
      completed: module.lessons
          .where((lesson) => progress.lesson(module.id, lesson.id).completed)
          .length,
      total: module.lessons.length,
    );

/// Progress of the whole trail: the lessons of every module given.
Completion trailCompletion(List<Module> modules, StudentProgress progress) {
  var completed = 0;
  var total = 0;
  for (final module in modules) {
    final completion = moduleCompletion(module, progress);
    completed += completion.completed;
    total += completion.total;
  }
  return Completion(completed: completed, total: total);
}

/// Whether a lesson can be started (RN-27): the first lesson, a lesson
/// whose previous one is completed, or a lesson already completed (so a
/// module update never locks work already done). Modules are free among
/// themselves.
bool isLessonOpen(Module module, String lessonId, StudentProgress progress) {
  final index = module.indexOfLesson(lessonId);
  if (index < 0) return false;
  if (index == 0 || progress.lesson(module.id, lessonId).completed) return true;
  return progress.lesson(module.id, module.lessons[index - 1].id).completed;
}

/// The first lesson of [module] not completed yet, or null when the module
/// is completed.
Lesson? nextLesson(Module module, StudentProgress progress) {
  for (final lesson in module.lessons) {
    if (!progress.lesson(module.id, lesson.id).completed) return lesson;
  }
  return null;
}
