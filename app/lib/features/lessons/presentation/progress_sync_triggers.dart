import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../classroom/presentation/session.dart';
import 'progress_sync_providers.dart';

/// Syncs the progress when a student is on the device: at app start, right
/// after entering a class, and each time the app comes back to the
/// foreground. These ask the server even with nothing waiting, so progress
/// from another device or from before a change of phone (RN-51) arrives.
/// Saved attempts trigger it from the progress notifier.
class ProgressSyncTriggers extends ConsumerStatefulWidget {
  const ProgressSyncTriggers({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ProgressSyncTriggers> createState() =>
      _ProgressSyncTriggersState();
}

class _ProgressSyncTriggersState extends ConsumerState<ProgressSyncTriggers> {
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (ref.read(progressSyncProvider) == null) return;
    // Fires when the saved student is loaded and when one enters a class.
    ref.listenManual(sessionProvider, (previous, next) {
      if (previous?.value == null && next.value != null) _sync();
    }, fireImmediately: true);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (ref.read(sessionProvider).value != null) _sync();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle?.dispose();
    super.dispose();
  }

  void _sync() {
    final runner = ref.read(progressSyncProvider);
    if (runner != null) unawaited(runner.run(fetch: true));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
