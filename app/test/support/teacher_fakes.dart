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
  bool teacher = true;
  List<TeacherClass> list = [];
  final signIns = <(String, String)>[];
  int signOuts = 0;
  CreateClassResult? createResult;
  Exception? createFailure;
  Completer<void>? createGate;
  final creations = <(String, DateTime, List<String>)>[];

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
}
