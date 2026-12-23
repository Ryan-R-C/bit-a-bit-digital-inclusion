import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'module_screen.dart';
import 'module_update_notice.dart';
import 'trail_download.dart';
import 'trail_model.dart';

/// One module in the trail: a card for what the student has, and below it
/// the action that fits (download, continue, update, progress or error).
class TrailModuleTile extends ConsumerWidget {
  const TrailModuleTile({
    required this.item,
    required this.progress,
    required this.canDownload,
    super.key,
  });

  final TrailModule item;
  final StudentProgress progress;

  /// False when there is no content origin.
  final bool canDownload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final download = ref.watch(trailDownloadsProvider)[item.id];
    final downloads = ref.read(trailDownloadsProvider.notifier);
    final size = formatMegabytes(item.entry.sizeBytes);
    void open() => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ModuleScreen(moduleId: item.id)),
    );

    final module = item.module;
    final Widget card;
    final Widget action;
    if (module == null || !item.isInstalled) {
      card = AppModuleCard(
        title: item.title,
        subtitle: 'Para baixar · $size',
        state: ModuleCardState.notDownloaded,
        onTap: canDownload && download == null
            ? () => downloads.start(item.entry)
            : null,
      );
      action = switch (download) {
        TrailDownloading() => const SizedBox.shrink(),
        TrailDownloadFailed() => const SizedBox.shrink(),
        null when canDownload => AppButton(
          label: 'Baixar ($size)',
          icon: Icons.download,
          onPressed: () => downloads.start(item.entry),
        ),
        null => const SizedBox.shrink(),
      };
    } else {
      final completion = moduleCompletion(module, progress);
      card = AppModuleCard(
        title: item.title,
        subtitle:
            'Baixado · ${completion.completed} de ${completion.total} '
            'lições concluídas',
        state: completion.isComplete
            ? ModuleCardState.done
            : ModuleCardState.inProgress,
        progress: completion.fraction,
        onTap: open,
      );
      action = AppButton(
        label: completion.isComplete ? 'Rever lições' : 'Continuar',
        icon: Icons.play_arrow,
        variant: AppButtonVariant.outlined,
        onPressed: open,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        card,
        const SizedBox(height: SpaceTokens.xs),
        if (download is TrailDownloading)
          _DownloadProgress(title: item.title, state: download),
        if (download is TrailDownloadFailed)
          _DownloadError(
            message: download.message,
            onRetry: () => downloads.start(item.entry),
          ),
        if (download == null) action,
        if (download == null && item.hasUpdate) ...[
          const SizedBox(height: SpaceTokens.xs),
          ModuleUpdateNotice(
            moduleTitle: item.title,
            downloadBytes: item.entry.sizeBytes,
            isUpdate: true,
            onDownload: () => downloads.start(item.entry),
          ),
        ],
      ],
    );
  }
}

class _DownloadProgress extends StatelessWidget {
  const _DownloadProgress({required this.title, required this.state});

  final String title;
  final TrailDownloading state;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Baixando "$title"…', style: Theme.of(context).textTheme.bodyMedium),
      const SizedBox(height: SpaceTokens.xxs),
      AppProgressBar(
        value: state.fraction,
        label:
            '${formatMegabytes(state.doneBytes)} de '
            '${formatMegabytes(state.totalBytes)}',
      ),
    ],
  );
}

class _DownloadError extends StatelessWidget {
  const _DownloadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        liveRegion: true,
        container: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.error, color: Theme.of(context).colorScheme.error),
            const SizedBox(width: SpaceTokens.xs),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: SpaceTokens.xs),
      AppButton(
        label: 'Tentar de novo',
        icon: Icons.refresh,
        onPressed: onRetry,
      ),
    ],
  );
}
