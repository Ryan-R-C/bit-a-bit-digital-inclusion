import 'nickname.dart';

/// A student: a nickname linked to one class, nothing else (RN-01, RN-02).
final class Student {
  const Student({required this.nickname, required this.classroomId});

  final Nickname nickname;
  final String classroomId;
}

/// A class created by a teacher (RN-37, RN-41).
///
/// The format of [code] is defined in etapa 13, when codes are generated;
/// here it is opaque.
final class Classroom {
  Classroom({
    required this.id,
    required this.code,
    required List<String> moduleIds,
    required this.endsOn,
  }) : moduleIds = List.unmodifiable(moduleIds);

  final String id;
  final String code;

  /// Modules the teacher chose for the class (RN-37).
  final List<String> moduleIds;

  /// End of the school year; the class is deleted then (RN-41).
  final DateTime endsOn;
}
