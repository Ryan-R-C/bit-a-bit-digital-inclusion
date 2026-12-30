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

/// A student of a class, as their teacher sees them (RN-39).
final class StudentSummary {
  const StudentSummary({
    required this.id,
    required this.nickname,
    required this.completedLessons,
  });

  final String id;

  final String nickname;

  /// How many lessons the student has completed, in all modules.
  final int completedLessons;
}

/// What happened when a teacher asked for a new class (RN-37).
sealed class CreateClassResult {
  const CreateClassResult();
}

/// The class exists, with its new code.
final class ClassCreated extends CreateClassResult {
  const ClassCreated(this.teacherClass);

  final TeacherClass teacherClass;
}

/// The server refused the name: empty or too long.
final class InvalidClassName extends CreateClassResult {
  const InvalidClassName();
}

/// The server refused the end date: not after today, or more than 13 months
/// away.
final class InvalidEndDate extends CreateClassResult {
  const InvalidEndDate();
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

  /// Creates a class ending on [endsOn] (only the day counts), with the
  /// modules of [moduleIds], which may be empty. Network and server failures
  /// are thrown.
  Future<CreateClassResult> createClass(
    String name,
    DateTime endsOn,
    List<String> moduleIds,
  );

  /// The students of one of the teacher's classes, ordered by nickname,
  /// ignoring case and accents. Network and server failures are thrown.
  Future<List<StudentSummary>> students(String classId);

  /// Lets the next entry with this student's nickname, on another device,
  /// take the student over (RN-51). Returns when that window closes, in the
  /// device's time. Network and server failures are thrown.
  Future<DateTime> allowDeviceChange(String studentId);

  /// Removes the student from the class, deleting their progress in it.
  /// Network and server failures are thrown.
  Future<void> removeStudent(String studentId);

  /// Replaces the modules one of the teacher's classes uses (RN-37) and
  /// returns the class as it is now. Network and server failures are thrown.
  Future<TeacherClass> updateModules(String classId, List<String> moduleIds);

  /// Deletes the class, with its students' sessions, nicknames and progress
  /// (RN-41, RN-42). Network and server failures are thrown.
  Future<void> deleteClass(String classId);

  /// The days left of each of the teacher's classes that is deleted in 7 days
  /// or less, by class id (RN-41). Network and server failures are thrown.
  Future<Map<String, int>> expiryWarnings();

  /// Forgets the session on this device, with or without a connection.
  Future<void> signOut();
}

/// Null in builds without a Supabase project: there is no teacher role there.
final teacherGatewayProvider = Provider<TeacherGateway?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseTeacherGateway(client);
});
