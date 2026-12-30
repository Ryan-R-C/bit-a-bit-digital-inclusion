import 'dart:typed_data';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/presentation/trail_model.dart';
import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

/// A device with nothing downloaded and no content origin, so the tabs of
/// the shell load at once in widget tests (no sembast, no network).
List<Override> emptyDeviceOverrides({SyncQueue? queue}) => [
  moduleRepositoryProvider.overrideWith((ref) async => _NoModules()),
  moduleContentRepositoryProvider.overrideWith((ref) async => _NoContent()),
  progressRepositoryProvider.overrideWith((ref) async => _EmptyProgress()),
  syncQueueProvider.overrideWith((ref) async => queue ?? _NoQueue()),
  gameRulesProvider.overrideWith((ref) async => null),
  moduleDownloaderProvider.overrideWith((ref) async => null),
  contentUpdaterProvider.overrideWith((ref) async => null),
  trailModulesProvider.overrideWith((ref) async => const []),
];

final class _NoModules implements ModuleRepository {
  @override
  Future<List<Module>> downloadedModules() async => const [];

  @override
  Future<Module?> module(String id) async => null;
}

final class _NoContent implements ModuleContentRepository {
  @override
  Future<ModuleContent?> content(String moduleId) async => null;

  @override
  Future<Uint8List?> imageBytes(String moduleId, String imageId) async => null;
}

final class _EmptyProgress implements ProgressRepository {
  @override
  Future<StudentProgress> load() async => StudentProgress.empty;

  @override
  Future<void> save(StudentProgress progress) async {}
}

final class _NoQueue implements SyncQueue {
  @override
  Future<void> enqueue(StudentProgress progress) async {}

  @override
  Future<StudentProgress?> pending() async => null;

  @override
  Future<void> markSent(StudentProgress sent) async {}
}
