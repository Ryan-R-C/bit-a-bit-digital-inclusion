import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'supabase_config.dart';
import 'supabase_teacher_gateway.dart';

/// What happened when someone tried to sign in as a teacher (RN-36).
sealed class TeacherSignInResult {
  const TeacherSignInResult();
}

/// The account is a teacher's and is signed in.
final class TeacherSignedIn extends TeacherSignInResult {
  const TeacherSignedIn();
}

/// No account has this e-mail and password.
final class WrongCredentials extends TeacherSignInResult {
  const WrongCredentials();
}

/// The account exists but is not a teacher's; it was signed out again.
final class NotATeacher extends TeacherSignInResult {
  const NotATeacher();
}

/// A class as its teacher sees it (RN-38).
final class TeacherClass {
  const TeacherClass({
    required this.id,
    required this.name,
    required this.code,
    required this.endsOn,
    required this.moduleIds,
  });

  final String id;

  /// The teacher's label for the class, like "1º A".
  final String name;

  final ClassCode code;

  /// The day the class and its data are deleted (RN-41).
  final DateTime endsOn;

  final List<String> moduleIds;
}

/// The teacher's account and classes. Teachers sign in with e-mail and
/// password, by invitation only: there is no sign-up in the app.
abstract interface class TeacherGateway {
  /// Whether the stored session may be a teacher's: a user that is not
  /// anonymous, as students are. Answers without the network; [isTeacher]
  /// confirms it on the server.
  bool get hasTeacherSession;

  /// Signs in. Network and server failures are thrown, with no session left.
  Future<TeacherSignInResult> signIn(String email, String password);

  /// Whether the signed-in user has a row in `teachers`.
  Future<bool> isTeacher();

  /// The signed-in teacher's classes, ordered by name.
  Future<List<TeacherClass>> classes();

  /// Forgets the session on this device, with or without a connection.
  Future<void> signOut();
}

/// Null in builds without a Supabase project: there is no teacher role there.
final teacherGatewayProvider = Provider<TeacherGateway?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseTeacherGateway(client);
});
