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
