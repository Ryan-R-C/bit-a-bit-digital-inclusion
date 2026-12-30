import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sembast/sembast.dart';

import '../../lessons/data/data_providers.dart';

/// Keeps the student on the device, so reopening the app does not ask for
/// the class code again (RN-04). Only the nickname and the class id are
/// saved (RN-01).
abstract interface class StudentStore {
  Future<Student?> load();

  Future<void> save(Student student);

  /// Forgets the student of this device.
  Future<void> clear();

  /// The student whose progress is still on the device although they are no
  /// longer on it, or null. It survives the app being closed.
  Future<Student?> previous();

  Future<void> setPrevious(Student? student);
}

/// [StudentStore] in the app database (sembast; IndexedDB on the web).
final class SembastStudentStore implements StudentStore {
  SembastStudentStore(this._db);

  final DatabaseClient _db;

  // Same store as the rest of the app database (`appStore` in the data
  // package, which is not exported).
  static final _store = StoreRef<String, Object?>('app');
  static final _record = _store.record('student');
  static final _previous = _store.record('previousStudent');

  @override
  Future<Student?> load() => _read(_record);

  @override
  Future<void> save(Student student) => _write(_record, student);

  @override
  Future<void> clear() => _record.delete(_db);

  @override
  Future<Student?> previous() => _read(_previous);

  @override
  Future<void> setPrevious(Student? student) =>
      student == null ? _previous.delete(_db) : _write(_previous, student);

  Future<Student?> _read(RecordRef<String, Object?> record) async {
    final json = await record.get(_db);
    if (json is! Map) return null;
    final nickname = json['nickname'];
    final classroomId = json['classroomId'];
    if (nickname is! String || classroomId is! String) return null;
    if (Nickname.validate(nickname) != null) return null;
    return Student(nickname: Nickname(nickname), classroomId: classroomId);
  }

  Future<void> _write(RecordRef<String, Object?> record, Student student) =>
      record.put(_db, {
        'nickname': student.nickname.value,
        'classroomId': student.classroomId,
      });
}

final studentStoreProvider = FutureProvider<StudentStore>(
  (ref) async =>
      SembastStudentStore((await ref.watch(localStorageProvider.future)).db),
);
