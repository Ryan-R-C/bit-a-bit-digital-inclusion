import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'teacher_gateway.dart';

/// [TeacherGateway] on Supabase Auth and the `teachers` and `classrooms`
/// tables of `supabase/migrations/`, whose row level security shows a
/// teacher only their own rows. Network and server failures are thrown.
final class SupabaseTeacherGateway implements TeacherGateway {
  const SupabaseTeacherGateway(this._client);

  final SupabaseClient _client;

  @override
  bool get hasTeacherSession {
    final user = _client.auth.currentUser;
    return user != null && !user.isAnonymous;
  }

  @override
  Future<TeacherSignInResult> signIn(String email, String password) async {
    try {
      await _client.auth.signInWithPassword(email: email, password: password);
    } on AuthException catch (error) {
      if (error.code == 'invalid_credentials') return const WrongCredentials();
      rethrow;
    }
    // Only a confirmed teacher keeps the session: left behind, it would also
    // stop a student from entering a class on this device.
    var confirmed = false;
    try {
      confirmed = await isTeacher();
    } finally {
      if (!confirmed) await signOut();
    }
    return confirmed ? const TeacherSignedIn() : const NotATeacher();
  }

  @override
  Future<bool> isTeacher() async {
    final user = _client.auth.currentUser;
    if (user == null) return false;
    final row = await _client
        .from('teachers')
        .select('id')
        .eq('id', user.id)
        .maybeSingle();
    return row != null;
  }

  @override
  Future<List<TeacherClass>> classes() async {
    final rows = await _client
        .from('classrooms')
        .select(_classColumns)
        .order('name', ascending: true);
    return [for (final row in rows) _teacherClass(row)];
  }

  @override
  Future<CreateClassResult> createClass(
    String name,
    DateTime endsOn,
    List<String> moduleIds,
  ) async {
    try {
      final row = await _client.rpc<Map<String, dynamic>>(
        'create_classroom',
        params: {
          'classroom_name': name,
          'end_date': _day(endsOn),
          'modules': moduleIds,
        },
      );
      return ClassCreated(_teacherClass(row));
    } on PostgrestException catch (error) {
      // 23514 is a check constraint; its name says which field was wrong.
      if (error.code == '23514') {
        if (error.message.contains('classrooms_name_check')) {
          return const InvalidClassName();
        }
        if (error.message.contains('classrooms_ends_')) {
          return const InvalidEndDate();
        }
      }
      rethrow;
    }
  }

  @override
  Future<List<StudentSummary>> students(String classId) async {
    // The filter is on the embedded rows: a student with no completed lesson
    // still comes, with an empty list.
    final rows = await _client
        .from('students')
        .select('id, nickname, lesson_progress(lesson_id)')
        .eq('classroom_id', classId)
        .eq('lesson_progress.completed', true);
    return [
      for (final row in rows)
        StudentSummary(
          id: row['id'] as String,
          nickname: row['nickname'] as String,
          completedLessons: (row['lesson_progress'] as List).length,
        ),
    ]..sort((a, b) => _sortKey(a.nickname).compareTo(_sortKey(b.nickname)));
  }

  @override
  Future<DateTime> allowDeviceChange(String studentId) async {
    final closesAt = await _client.rpc<String>(
      'allow_device_change',
      params: {'student': studentId},
    );
    return DateTime.parse(closesAt).toLocal();
  }

  @override
  Future<void> removeStudent(String studentId) =>
      _client.from('students').delete().eq('id', studentId);

  @override
  Future<TeacherClass> updateModules(
    String classId,
    List<String> moduleIds,
  ) async {
    final row = await _client
        .from('classrooms')
        .update({'module_ids': moduleIds})
        .eq('id', classId)
        .select(_classColumns)
        .single();
    return _teacherClass(row);
  }

  @override
  Future<void> deleteClass(String classId) =>
      _client.from('classrooms').delete().eq('id', classId);

  @override
  Future<Map<String, int>> expiryWarnings() async {
    // The view has only the teacher's classes that end within 7 days.
    final rows = await _client
        .from('classroom_expiry_warnings')
        .select('id, days_left');
    return {
      for (final row in rows) row['id'] as String: row['days_left'] as int,
    };
  }

  static const _classColumns = 'id, name, code, ends_on, module_ids';

  /// [nickname] in lower case and without accents. Nicknames have Latin
  /// letters, digits and spaces only (RN-50).
  static String _sortKey(String nickname) {
    var key = nickname.toLowerCase();
    for (final MapEntry(key: letter, value: accented) in _accents.entries) {
      key = key.replaceAll(RegExp('[$accented]'), letter);
    }
    return key;
  }

  static const _accents = {
    'a': 'àáâãäå',
    'c': 'ç',
    'e': 'èéêë',
    'i': 'ìíîï',
    'n': 'ñ',
    'o': 'òóôõöø',
    'u': 'ùúûü',
    'y': 'ýÿ',
  };

  static TeacherClass _teacherClass(Map<String, dynamic> row) => TeacherClass(
    id: row['id'] as String,
    name: row['name'] as String,
    code: ClassCode(row['code'] as String),
    endsOn: DateTime.parse(row['ends_on'] as String),
    moduleIds: List<String>.from(row['module_ids'] as List),
  );

  static String _day(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } on Exception catch (error) {
      // The session is already gone from the device; only telling the
      // server failed.
      debugPrint('Could not tell the server about the sign-out: $error');
    }
  }
}
