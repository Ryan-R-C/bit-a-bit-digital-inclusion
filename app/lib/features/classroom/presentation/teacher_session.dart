import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/teacher_gateway.dart';

/// Whether this device is signed in as a teacher (RN-36). At app start it
/// follows the stored session; the teacher home confirms it on the server.
final teacherSessionProvider = NotifierProvider<TeacherSessionNotifier, bool>(
  TeacherSessionNotifier.new,
);

class TeacherSessionNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(teacherGatewayProvider)?.hasTeacherSession ?? false;

  Future<TeacherSignInResult> signIn(String email, String password) async {
    final result = await ref
        .read(teacherGatewayProvider)!
        .signIn(email, password);
    if (result is TeacherSignedIn) state = true;
    return result;
  }

  Future<void> signOut() async {
    await ref.read(teacherGatewayProvider)!.signOut();
    state = false;
  }
}
