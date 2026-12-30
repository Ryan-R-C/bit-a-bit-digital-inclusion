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

  Future<void> joined(Student student) async {
    await (await ref.read(studentStoreProvider.future)).save(student);
    ref.read(progressProvider.notifier).reopen();
    ref.read(removedFromClassProvider.notifier).set(false);
    state = AsyncData(student);
  }

  /// Back to the entry screen, because the server no longer has this
  /// student. Their progress is deleted from the device, which may be shared
  /// (RN-42); downloaded modules and settings stay. Does nothing with no
  /// student on the device.
  Future<void> leave() =>
      _leaving ??= _leave().whenComplete(() => _leaving = null);

  Future<void> _leave() async {
    final store = await ref.read(studentStoreProvider.future);
    if (await store.load() == null) return;
    // The student goes last: if the app closes in between, the next sync
    // finds them gone again and finishes.
    await ref.read(progressProvider.notifier).wipe();
    ref.invalidate(attemptGainProvider);
    await store.clear();
    final signingOut = ref.read(classroomGatewayProvider).leave();
    ref.read(removedFromClassProvider.notifier).set(true);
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
