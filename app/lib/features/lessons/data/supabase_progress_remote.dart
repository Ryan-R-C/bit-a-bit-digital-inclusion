import 'package:domain/domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The session is not linked to a student, so there is nowhere to send the
/// progress. It stays on the device.
final class NoStudentException implements Exception {
  const NoStudentException();

  @override
  String toString() => 'NoStudentException: the session has no student.';
}

/// The server side of the progress sync, on the `lesson_progress` table.
///
/// The database keeps the greatest of each field on every update (RN-35), so
/// the device just upserts what it has. Failures are thrown as exceptions.
final class SupabaseProgressRemote implements ProgressRemote {
  const SupabaseProgressRemote(this._client);

  final SupabaseClient _client;

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    final studentId = await _studentId();
    if (progress.lessons.isNotEmpty) {
      await _client.from(_progressTable).upsert([
        for (final lesson in progress.lessons) _toRow(studentId, lesson),
      ], onConflict: 'student_id,module_id,lesson_id');
    }
    // Rows of lessons the app no longer has are kept too, so the merge on the
    // device does not lose them.
    final rows = await _client
        .from(_progressTable)
        .select()
        .eq('student_id', studentId);
    return StudentProgress(lessons: rows.map(_fromRow));
  }

  /// Row level security shows a student only their own row.
  Future<String> _studentId() async {
    final students = await _client.from('students').select('id');
    if (students.length != 1) throw const NoStudentException();
    return students.single['id'] as String;
  }

  static const _progressTable = 'lesson_progress';

  static Map<String, Object?> _toRow(String studentId, LessonProgress lesson) =>
      {
        'student_id': studentId,
        'module_id': lesson.moduleId,
        'lesson_id': lesson.lessonId,
        'completed': lesson.completed,
        'best_correct': lesson.best?.correctCount,
        'best_total': lesson.best?.questionCount,
        'max_correct': lesson.maxCorrectCount,
        'narration_completed': lesson.narrationCompleted,
      };

  static LessonProgress _fromRow(Map<String, dynamic> row) => LessonProgress(
    moduleId: row['module_id'] as String,
    lessonId: row['lesson_id'] as String,
    best: switch ((row['best_correct'], row['best_total'])) {
      (final int correct, final int total) => LessonScore(
        correctCount: correct,
        questionCount: total,
      ),
      _ => null,
    },
    completed: row['completed'] as bool,
    narrationCompleted: row['narration_completed'] as bool,
    maxCorrectCount: row['max_correct'] as int,
  );
}
