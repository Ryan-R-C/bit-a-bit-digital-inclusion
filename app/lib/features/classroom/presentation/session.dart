import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The student who joined a class on this device, or null (RN-02: nothing
/// opens before the class code).
final sessionProvider = NotifierProvider<SessionNotifier, Student?>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<Student?> {
  @override
  Student? build() => null;

  void joined(Student student) => state = student;
}
