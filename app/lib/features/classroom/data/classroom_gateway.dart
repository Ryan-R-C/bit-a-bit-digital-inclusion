import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'supabase_classroom_gateway.dart';
import 'supabase_config.dart';

/// What happened when a student tried to enter a class (RN-02, RN-51).
///
/// The cases mirror the answers of `join_classroom` in
/// `supabase/migrations/`: `joined` and `relinked` are both [Joined];
/// `invalid_code` is [ClassNotFound]; `nickname_taken` is [NicknameTaken];
/// `too_many_attempts` is [TooManyAttempts]. `invalid_nickname` never
/// reaches the server, because the app checks the nickname first.
sealed class JoinResult {
  const JoinResult();
}

/// The student is in the class.
final class Joined extends JoinResult {
  const Joined(this.student);

  final Student student;
}

/// No active class has this code: it is wrong or the class has ended.
final class ClassNotFound extends JoinResult {
  const ClassNotFound();
}

/// The class already has a student with this nickname (RN-50, RN-51).
final class NicknameTaken extends JoinResult {
  const NicknameTaken();
}

/// Too many wrong codes in a row; try again later.
final class TooManyAttempts extends JoinResult {
  const TooManyAttempts();
}

/// The door to the class: the only way a student enters (RN-02).
abstract interface class ClassroomGateway {
  Future<JoinResult> join(ClassCode code, Nickname nickname);

  /// Ends the session of this device, so the next entry is a new one. It
  /// works without a network.
  Future<void> leave();
}

/// Stand-in for builds without a Supabase project: accepts any valid code
/// and makes the student locally. It checks nothing about the class.
final class SimulatedClassroomGateway implements ClassroomGateway {
  const SimulatedClassroomGateway();

  @override
  Future<JoinResult> join(ClassCode code, Nickname nickname) async =>
      Joined(Student(nickname: nickname, classroomId: code.value));

  @override
  Future<void> leave() async {}
}

final classroomGatewayProvider = Provider<ClassroomGateway>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null
      ? const SimulatedClassroomGateway()
      : SupabaseClassroomGateway(client);
});
