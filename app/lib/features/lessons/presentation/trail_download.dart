import 'package:data/data.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/data_providers.dart';
import 'module_update_notice.dart';
import 'trail_model.dart';

/// Where a download is, per module id.
sealed class TrailDownloadState {
  const TrailDownloadState();
}

final class TrailDownloading extends TrailDownloadState {
  const TrailDownloading({required this.doneBytes, required this.totalBytes});

  final int doneBytes;
  final int totalBytes;

  double get fraction =>
      totalBytes <= 0 ? 0 : (doneBytes / totalBytes).clamp(0.0, 1.0);
}

final class TrailDownloadFailed extends TrailDownloadState {
  const TrailDownloadFailed(this.message);

  /// Already in words for the student.
  final String message;
}

/// What to tell the student when a download fails: what happened and what
/// to do, in short sentences. There is no free-space plugin (decision of
/// 09/12/2026), so the full disk message says how much the module needs.
String downloadErrorMessage(Object error) => switch (error) {
  ContentUnavailableException() =>
    'Sem internet agora. O que já foi baixado fica guardado. '
        'Conecte-se ao Wi-Fi e toque em "Tentar de novo".',
  CorruptDownloadException() =>
    'Um arquivo veio com defeito e foi descartado. '
        'Toque em "Tentar de novo" para baixar outra vez.',
  NotEnoughSpaceException(:final neededBytes) =>
    'Não há espaço no aparelho. Libere pelo menos '
        '${formatMegabytes(neededBytes)}: apague fotos, vídeos ou apps '
        'que você não usa. Depois toque em "Tentar de novo".',
  _ => 'Não foi possível baixar. Toque em "Tentar de novo".',
};

final trailDownloadsProvider =
    NotifierProvider<TrailDownloads, Map<String, TrailDownloadState>>(
      TrailDownloads.new,
    );

class TrailDownloads extends Notifier<Map<String, TrailDownloadState>> {
  @override
  Map<String, TrailDownloadState> build() => const {};

  /// Downloads [entry]. The student chose it; a second tap while it runs
  /// does nothing. On success the lists are rebuilt from the device.
  Future<void> start(CatalogEntry entry) async {
    if (state[entry.id] is TrailDownloading) return;
    void put(TrailDownloadState? next) {
      if (!ref.mounted) return;
      final copy = {...state};
      if (next == null) {
        copy.remove(entry.id);
      } else {
        copy[entry.id] = next;
      }
      state = copy;
    }

    put(TrailDownloading(doneBytes: 0, totalBytes: entry.sizeBytes));
    try {
      final downloader = await ref.read(moduleDownloaderProvider.future);
      if (downloader == null) {
        put(
          const TrailDownloadFailed(
            'Este aparelho não tem de onde baixar os módulos.',
          ),
        );
        return;
      }
      await downloader.download(
        entry,
        onProgress: (bytes) => put(
          TrailDownloading(doneBytes: bytes, totalBytes: entry.sizeBytes),
        ),
      );
      if (!ref.mounted) return;
      ref
        ..invalidate(moduleRepositoryProvider)
        ..invalidate(moduleContentRepositoryProvider)
        ..invalidate(trailModulesProvider);
      put(null);
    } on Object catch (error) {
      put(TrailDownloadFailed(downloadErrorMessage(error)));
    }
  }

  /// Fetches the catalog and the rules again. Returns an error message, or
  /// null when it worked or there is no origin.
  Future<String?> refreshCatalog() async {
    try {
      final updater = await ref.read(contentUpdaterProvider.future);
      if (updater == null) return null;
      await updater.refresh();
      if (!ref.mounted) return null;
      ref
        ..invalidate(gameRulesProvider)
        ..invalidate(trailModulesProvider);
      return null;
    } on ContentUnavailableException {
      return 'Sem internet agora. Tente de novo quando conectar.';
    } on FormatException {
      return 'A lista de módulos veio com defeito. Tente de novo mais tarde.';
    }
  }
}
