import 'dart:math';

import 'class_code.dart';
import 'nickname.dart';

/// A student: a nickname linked to one class, nothing else (RN-01, RN-02).
final class Student {
  const Student({required this.nickname, required this.classroomId});

  final Nickname nickname;
  final String classroomId;
}

/// A class created by a teacher (RN-37, RN-41).
///
final class Classroom {
  Classroom({
    required this.id,
    required this.code,
    required List<String> moduleIds,
    required this.endsOn,
  }) : moduleIds = List.unmodifiable(moduleIds);

  final String id;
  final ClassCode code;

  /// Modules the teacher chose for the class (RN-37).
  final List<String> moduleIds;

  /// End of the school year; the class is deleted then (RN-41).
  final DateTime endsOn;

  /// How long a class may last, so data is never kept indefinitely
  /// (RN-41; approved on 09/12/2026, etapa 13).
  static const maxMonths = 13;

  /// The latest end date for a class created on [createdOn]: the same day
  /// [maxMonths] later, or the last day of that month when it is shorter
  /// (as PostgreSQL adds intervals). Returns a UTC date.
  static DateTime latestEndFor(DateTime createdOn) {
    final monthIndex = createdOn.month - 1 + maxMonths;
    final year = createdOn.year + monthIndex ~/ 12;
    final month = monthIndex % 12 + 1;
    final lastDay = DateTime.utc(year, month + 1, 0).day;
    return DateTime.utc(year, month, min(createdOn.day, lastDay));
  }
}
