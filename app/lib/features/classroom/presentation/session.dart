import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/student_store.dart';

/// The student who joined a class on this device, or null (RN-02: nothing
/// opens before the class code). Loads the saved student on start.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, Student?>(
  SessionNotifier.new,
);

class SessionNotifier extends AsyncNotifier<Student?> {
  @override
  Future<Student?> build() async =>
      (await ref.watch(studentStoreProvider.future)).load();

  Future<void> joined(Student student) async {
    await (await ref.read(studentStoreProvider.future)).save(student);
    state = AsyncData(student);
  }
}
