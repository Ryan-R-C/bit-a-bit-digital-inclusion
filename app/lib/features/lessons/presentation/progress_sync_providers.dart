import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../classroom/data/supabase_config.dart';
import '../../classroom/presentation/session.dart';
import '../data/data_providers.dart';
import '../data/progress_sync_runner.dart';
import '../data/supabase_progress_remote.dart';
import 'progress_notifier.dart';

/// The server side of the sync, or null when the build has no Supabase
/// project.
final progressRemoteProvider = Provider<ProgressRemote?>((ref) {
  final client = ref.watch(supabaseClientProvider);
  return client == null ? null : SupabaseProgressRemote(client);
});

/// Null when there is nowhere to sync to.
final progressSyncProvider = Provider<ProgressSyncRunner?>((ref) {
  final remote = ref.watch(progressRemoteProvider);
  if (remote == null) return null;
  return ProgressSyncRunner(
    load: () async => ProgressSync(
      repository: await ref.read(progressRepositoryProvider.future),
      queue: await ref.read(syncQueueProvider.future),
      remote: remote,
    ),
    onSent: () => ref.read(progressProvider.notifier).refreshFromDevice(),
    onStudentGone: (confirmed) =>
        ref.read(sessionProvider.notifier).leave(confirmed: confirmed),
  );
});
