import 'dart:async';

import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:domain/domain.dart';

/// A teacher account in memory.
final class FakeTeacherGateway implements TeacherGateway {
  TeacherSignInResult result = const TeacherSignedIn();
  Exception? signInFailure;
  Exception? classesFailure;
  Completer<void>? signInGate;
  Completer<void>? classesGate;
  bool teacher = true;
  List<TeacherClass> list = [];
  final signIns = <(String, String)>[];
  int signOuts = 0;
  CreateClassResult? createResult;
  Exception? createFailure;
  Completer<void>? createGate;
  final creations = <(String, DateTime, List<String>)>[];

  Map<String, List<StudentSummary>> studentsByClass = {};
  Exception? studentsFailure;
  Completer<void>? studentsGate;
  Exception? actionFailure;
  Completer<void>? actionGate;
  DateTime closesAt = DateTime(2026, 12, 25, 14, 5);
  final deviceChanges = <String>[];
  final removals = <String>[];

  Map<String, int> warnings = {};
  Exception? warningsFailure;
  final moduleUpdates = <(String, List<String>)>[];
  final deletions = <String>[];

  @override
  bool hasTeacherSession = false;

  @override
  Future<TeacherSignInResult> signIn(String email, String password) async {
    signIns.add((email, password));
    await signInGate?.future;
    if (signInFailure case final failure?) throw failure;
    if (result is TeacherSignedIn) hasTeacherSession = true;
    return result;
  }

  @override
  Future<bool> isTeacher() async {
    if (classesFailure case final failure?) throw failure;
    return teacher;
  }

  @override
  Future<List<TeacherClass>> classes() async {
    await classesGate?.future;
    if (classesFailure case final failure?) throw failure;
    return list;
  }

  /// Adds the class to [list], unless [createResult] or [createFailure]
  /// says otherwise.
  @override
  Future<CreateClassResult> createClass(
    String name,
    DateTime endsOn,
    List<String> moduleIds,
  ) async {
    creations.add((name, endsOn, moduleIds));
    await createGate?.future;
    if (createFailure case final failure?) throw failure;
    if (createResult case final result?) return result;
    final created = TeacherClass(
      id: 'new',
      name: name,
      code: ClassCode('ABC234'),
      endsOn: endsOn,
      moduleIds: moduleIds,
    );
    list = [...list, created];
    return ClassCreated(created);
  }

  @override
  Future<List<StudentSummary>> students(String classId) async {
    await studentsGate?.future;
    if (studentsFailure case final failure?) throw failure;
    return studentsByClass[classId] ?? const [];
  }

  @override
  Future<DateTime> allowDeviceChange(String studentId) async {
    deviceChanges.add(studentId);
    if (actionFailure case final failure?) throw failure;
    return closesAt;
  }

  @override
  Future<void> removeStudent(String studentId) async {
    removals.add(studentId);
    if (actionFailure case final failure?) throw failure;
    studentsByClass = {
      for (final MapEntry(:key, :value) in studentsByClass.entries)
        key: [
          for (final student in value)
            if (student.id != studentId) student,
        ],
    };
  }

  @override
  Future<TeacherClass> updateModules(
    String classId,
    List<String> moduleIds,
  ) async {
    moduleUpdates.add((classId, moduleIds));
    await actionGate?.future;
    if (actionFailure case final failure?) throw failure;
    final old = list.firstWhere((one) => one.id == classId);
    final updated = TeacherClass(
      id: old.id,
      name: old.name,
      code: old.code,
      endsOn: old.endsOn,
      moduleIds: moduleIds,
    );
    list = [for (final one in list) one.id == classId ? updated : one];
    return updated;
  }

  @override
  Future<void> deleteClass(String classId) async {
    deletions.add(classId);
    await actionGate?.future;
    if (actionFailure case final failure?) throw failure;
    list = [
      for (final one in list)
        if (one.id != classId) one,
    ];
  }

  @override
  Future<Map<String, int>> expiryWarnings() async {
    if (warningsFailure case final failure?) throw failure;
    return warnings;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    hasTeacherSession = false;
  }
}

final class MemoryStudentStore implements StudentStore {
  Student? saved;

  @override
  Future<Student?> load() async => saved;

  @override
  Future<void> save(Student student) async => saved = student;

  @override
  Future<void> clear() async => saved = null;

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}
