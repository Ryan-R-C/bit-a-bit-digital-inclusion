import '../challenges/question.dart';

/// A lesson as the rules see it: an id and its questions in order.
final class Lesson {
  Lesson({required this.id, required List<Question> questions})
      : questions = List.unmodifiable(questions) {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'must not be empty');
    if (questions.isEmpty) {
      throw ArgumentError('Lesson $id has no questions.');
    }
    if (questions.map((q) => q.id).toSet().length != questions.length) {
      throw ArgumentError('Lesson $id has repeated question ids.');
    }
  }

  final String id;
  final List<Question> questions;
}

/// A module: its lessons in the order they must be done (RN-27).
final class Module {
  Module({required this.id, required List<Lesson> lessons})
      : lessons = List.unmodifiable(lessons) {
    if (id.isEmpty) throw ArgumentError.value(id, 'id', 'must not be empty');
    if (lessons.isEmpty) throw ArgumentError('Module $id has no lessons.');
    if (lessons.map((l) => l.id).toSet().length != lessons.length) {
      throw ArgumentError('Module $id has repeated lesson ids.');
    }
  }

  final String id;
  final List<Lesson> lessons;

  int indexOfLesson(String lessonId) =>
      lessons.indexWhere((lesson) => lesson.id == lessonId);
}
