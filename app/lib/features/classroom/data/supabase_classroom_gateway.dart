import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'classroom_gateway.dart';

/// `join_classroom` answered something the entry screen cannot lead to.
final class ClassroomGatewayException implements Exception {
  const ClassroomGatewayException(this.status);

  final Object? status;

  @override
  String toString() =>
      'ClassroomGatewayException: join_classroom answered "$status"';
}

/// [ClassroomGateway] on Supabase: an anonymous session (RN-02) and the
/// `join_classroom` function of `supabase/migrations/`. Network and server
/// failures are thrown.
final class SupabaseClassroomGateway implements ClassroomGateway {
  const SupabaseClassroomGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<JoinResult> join(ClassCode code, Nickname nickname) async {
    if (_client.auth.currentSession == null) {
      await _client.auth.signInAnonymously();
    }
    final answer = await _client.rpc<Map<String, dynamic>>(
      'join_classroom',
      params: {'class_code': code.value, 'student_nickname': nickname.value},
    );
    return switch (answer['status']) {
      'joined' || 'relinked' => _joined(nickname, answer),
      // The session already is a student, maybe under another nickname.
      'already_joined' => _joined(
        await _nicknameOf(answer['student_id'] as String),
        answer,
      ),
      'invalid_code' => const ClassNotFound(),
      'nickname_taken' => const NicknameTaken(),
      'too_many_attempts' => const TooManyAttempts(),
      final status => throw ClassroomGatewayException(status),
    };
  }

  @override
  Future<void> leave() async {
    try {
      // Removes the session on the device before asking the server.
      // A request that never answers must not hold the sync that waits.
      await _client.auth
          .signOut(scope: SignOutScope.local)
          .timeout(const Duration(seconds: 10));
    } on Exception catch (error) {
      debugPrint('Could not tell the server about the sign-out: $error');
    }
  }

  static Joined _joined(Nickname nickname, Map<String, dynamic> answer) =>
      Joined(
        Student(
          nickname: nickname,
          classroomId: answer['classroom_id'] as String,
        ),
      );

  Future<Nickname> _nicknameOf(String studentId) async {
    final row = await _client
        .from('students')
        .select('nickname')
        .eq('id', studentId)
        .single();
    return Nickname(row['nickname'] as String);
  }
}
