import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/teacher_gateway.dart';
import 'session.dart';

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
    if (result is TeacherSignedIn) {
      // The notice about a student leaving is not for the teacher.
      ref.read(removedFromClassProvider.notifier).set(false);
      state = true;
    }
    return result;
  }

  Future<void> signOut() async {
    await ref.read(teacherGatewayProvider)!.signOut();
    state = false;
  }
}
