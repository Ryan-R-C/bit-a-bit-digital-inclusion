import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'content_config.dart';
import 'just_audio_narration_player.dart';
import 'local_storage.dart';
import 'narration_player.dart';

/// The local storage, opened once.
final localStorageProvider = FutureProvider<LocalStorage>((ref) async {
  final storage = await openLocalStorage();
  ref.onDispose(storage.close);
  return storage;
});

/// The content origin, or null when it is not configured.
final contentRemoteProvider = Provider<ContentRemote?>((ref) {
  final uri = contentBaseUri();
  if (uri == null) return null;
  final remote = HttpContentRemote(uri);
  ref.onDispose(remote.close);
  return remote;
});

final moduleIndexProvider = FutureProvider<ModuleIndex>(
  (ref) async => ModuleIndex((await ref.watch(localStorageProvider.future)).db),
);

final moduleRepositoryProvider = FutureProvider<ModuleRepository>(
  (ref) async => LocalModuleRepository(
    index: await ref.watch(moduleIndexProvider.future),
    blobs: (await ref.watch(localStorageProvider.future)).blobs,
  ),
);

final progressRepositoryProvider = FutureProvider<ProgressRepository>(
  (ref) async => LocalProgressRepository(
    (await ref.watch(localStorageProvider.future)).db,
  ),
);

final syncQueueProvider = FutureProvider<SyncQueue>(
  (ref) async =>
      LocalSyncQueue((await ref.watch(localStorageProvider.future)).db),
);

/// Null when there is no content origin: nothing to download from.
final contentUpdaterProvider = FutureProvider<ContentUpdater?>((ref) async {
  final remote = ref.watch(contentRemoteProvider);
  if (remote == null) return null;
  return ContentUpdater(
    remote: remote,
    index: await ref.watch(moduleIndexProvider.future),
  );
});

/// Null when there is no content origin. The student starts each download
/// (decision of 09/12/2026).
final moduleDownloaderProvider = FutureProvider<ModuleDownloader?>((ref) async {
  final remote = ref.watch(contentRemoteProvider);
  if (remote == null) return null;
  return ModuleDownloader(
    remote: remote,
    blobs: (await ref.watch(localStorageProvider.future)).blobs,
    index: await ref.watch(moduleIndexProvider.future),
  );
});

/// The rules of the last content refresh (`rules.json`), or null before the
/// first one.
final gameRulesProvider = FutureProvider<GameRules?>(
  (ref) async => (await ref.watch(moduleIndexProvider.future)).rules(),
);

/// The one reader of downloaded modules, so its cache is shared.
final _localContentProvider = FutureProvider<LocalModuleContentRepository>(
  (ref) async => LocalModuleContentRepository(
    index: await ref.watch(moduleIndexProvider.future),
    blobs: (await ref.watch(localStorageProvider.future)).blobs,
  ),
);

/// The text, glossary and images of downloaded modules.
final moduleContentRepositoryProvider = FutureProvider<ModuleContentRepository>(
  (ref) => ref.watch(_localContentProvider.future),
);

/// Finds the narration file of a downloaded lesson.
final narrationRepositoryProvider = FutureProvider<NarrationRepository>(
  (ref) => ref.watch(_localContentProvider.future),
);

/// Makes a narration player for a lesson screen, which disposes it.
final narrationPlayerFactoryProvider =
    FutureProvider<NarrationPlayer Function()>((ref) async {
      final blobs = (await ref.watch(localStorageProvider.future)).blobs;
      return () => JustAudioNarrationPlayer(blobs);
    });
