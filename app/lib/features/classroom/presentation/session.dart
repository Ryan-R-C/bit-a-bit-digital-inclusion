import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../challenges/presentation/attempt_gain.dart';
import '../../lessons/presentation/progress_notifier.dart';
import '../data/classroom_gateway.dart';
import '../data/student_store.dart';

/// The student who joined a class on this device, or null (RN-02: nothing
/// opens before the class code). Loads the saved student on start.
final sessionProvider = AsyncNotifierProvider<SessionNotifier, Student?>(
  SessionNotifier.new,
);

class SessionNotifier extends AsyncNotifier<Student?> {
  Future<void>? _leaving;

  @override
  Future<Student?> build() async =>
      (await ref.watch(studentStoreProvider.future)).load();

  /// Progress left by a student who was not confirmed gone stays for them
  /// (same nickname, ignoring case, in the same class) and is deleted before
  /// anyone else starts.
  Future<void> joined(Student student) async {
    final store = await ref.read(studentStoreProvider.future);
    final progress = ref.read(progressProvider.notifier);
    final previous = await store.previous();
    if (previous != null &&
        (previous.classroomId != student.classroomId ||
            previous.nickname != student.nickname)) {
      await progress.wipe();
    }
    await store.save(student);
    await store.setPrevious(null);
    await progress.reopen();
    ref.read(removedFromClassProvider.notifier).set(false);
    state = AsyncData(student);
  }

  /// Back to the entry screen, because this device has no student on the
  /// server any more. With [confirmed], the server said they are gone, and
  /// their progress is deleted from the device, which may be shared (RN-42).
  /// Otherwise it stays, hidden, until the next [joined]. Downloaded modules
  /// and settings stay either way. Does nothing with no student on the
  /// device.
  Future<void> leave({required bool confirmed}) => _leaving ??= _leave(
    confirmed: confirmed,
    removed: true,
  ).whenComplete(() => _leaving = null);

  /// The student chose to leave ("Sair", for a shared computer): back to the
  /// entry screen, with their progress deleted from the device as in
  /// [leave] when confirmed, and no notice. The server keeps their progress;
  /// to come back with the same nickname, here or on another device, the
  /// teacher allows a change of device (RN-51). Send what is waiting first
  /// (see `sendBeforeSignOutProvider`): what was not sent is lost.
  Future<void> signOut() => _leaving ??= _leave(
    confirmed: true,
    removed: false,
  ).whenComplete(() => _leaving = null);

  Future<void> _leave({required bool confirmed, required bool removed}) async {
    final store = await ref.read(studentStoreProvider.future);
    final student = await store.load();
    if (student == null) return;
    // The student goes last: if the app closes in between, the next sync
    // finds them gone again and finishes.
    final progress = ref.read(progressProvider.notifier);
    if (confirmed) {
      await progress.wipe();
      await store.setPrevious(null);
    } else {
      await store.setPrevious(student);
      await progress.close();
    }
    ref.invalidate(attemptGainProvider);
    await store.clear();
    final signingOut = ref.read(classroomGatewayProvider).leave();
    ref.read(removedFromClassProvider.notifier).set(removed);
    state = const AsyncData(null);
    await signingOut;
  }
}

/// Whether the student was just taken off this device by [SessionNotifier.leave],
/// so the entry screen says why. It is not saved: after a restart, the screen
/// is the usual one, which the next person on a shared computer should see.
final removedFromClassProvider =
    NotifierProvider<RemovedFromClassNotifier, bool>(
      RemovedFromClassNotifier.new,
    );

class RemovedFromClassNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  // ignore: use_setters_to_change_properties
  void set(bool removed) => state = removed;
}
