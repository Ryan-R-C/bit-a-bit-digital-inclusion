import 'package:domain/domain.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// The session is not linked to a student, or there is no session left: the
/// student was removed, their class was deleted or they moved to another
/// device (RN-41, RN-42, RN-51). There is nowhere to send the progress.
final class NoStudentException implements Exception {
  const NoStudentException();

  @override
  String toString() => 'NoStudentException: the session has no student.';
}

/// The server side of the progress sync, on the `lesson_progress` and
/// `kept_medals` tables.
///
/// The database keeps the greatest of each field on every update (RN-35) and
/// never drops a medal (RN-30), so the device just upserts what it has.
/// Failures are thrown as exceptions.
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
    if (progress.keptMedals.isNotEmpty) {
      await _client
          .from(_medalsTable)
          .upsert(
            [
              for (final medal in progress.keptMedals)
                _toMedalRow(studentId, medal),
            ],
            onConflict: 'student_id,kind,module_id',
            ignoreDuplicates: true,
          );
    }
    // Rows of lessons the app no longer has are kept too, so the merge on the
    // device does not lose them.
    final rows = await _client
        .from(_progressTable)
        .select()
        .eq('student_id', studentId);
    final medals = await _client
        .from(_medalsTable)
        .select()
        .eq('student_id', studentId);
    return StudentProgress(
      lessons: rows.map(_fromRow),
      keptMedals: medals.map(_fromMedalRow).toSet(),
    );
  }

  /// Row level security shows a student only their own row.
  Future<String> _studentId() async {
    await _requireSession();
    final students = await _client.from('students').select('id');
    if (students.length != 1) throw const NoStudentException();
    return students.single['id'] as String;
  }

  /// The server deletes the session of a student it removes, so the token
  /// refresh is refused and the client signs out. A refresh that could not
  /// reach the server keeps the session, and its error is thrown.
  Future<void> _requireSession() async {
    try {
      await _client.auth.getSession();
    } on AuthException {
      if (_client.auth.currentSession != null) rethrow;
    }
    if (_client.auth.currentSession == null) throw const NoStudentException();
  }

  static const _progressTable = 'lesson_progress';
  static const _medalsTable = 'kept_medals';

  static const _moduleCompleted = 'module_completed';
  static const _perfectLesson = 'perfect_lesson';
  static const _fullNarration = 'full_narration';

  /// The lesson medals belong to no module, so their `module_id` is empty.
  static Map<String, Object?> _toMedalRow(String studentId, Medal medal) {
    final (kind, moduleId) = switch (medal) {
      ModuleCompletedMedal(:final moduleId) => (_moduleCompleted, moduleId),
      PerfectLessonMedal() => (_perfectLesson, ''),
      FullNarrationMedal() => (_fullNarration, ''),
    };
    return {'student_id': studentId, 'kind': kind, 'module_id': moduleId};
  }

  static Medal _fromMedalRow(Map<String, dynamic> row) => switch (row['kind']) {
    _moduleCompleted => ModuleCompletedMedal(row['module_id'] as String),
    _perfectLesson => const PerfectLessonMedal(),
    _fullNarration => const FullNarrationMedal(),
    final kind => throw FormatException('Unknown medal "$kind".'),
  };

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
