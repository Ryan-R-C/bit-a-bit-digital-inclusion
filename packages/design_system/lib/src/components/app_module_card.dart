import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';
import 'card_shell.dart';

/// States of [AppModuleCard].
enum ModuleCardState {
  /// Not on the device yet.
  notDownloaded,

  /// Downloaded, with lessons to do.
  inProgress,

  /// All lessons done (RN-26); can still be opened to redo.
  done,
}

/// A module in the trail: title, optional description, its state in words
/// and, in progress, the progress bar with the number written.
class AppModuleCard extends StatelessWidget {
  /// Creates an [AppModuleCard].
  const AppModuleCard({
    required this.title,
    required this.state,
    this.subtitle,
    this.progress,
    this.onTap,
    this.focusNode,
    super.key,
  });

  /// Module title.
  final String title;

  /// Optional detail (e.g. "3 lições · 4,2 MB").
  final String? subtitle;

  /// Current state.
  final ModuleCardState state;

  /// Progress from 0 to 1 (RN-26), shown while [ModuleCardState.inProgress].
  final double? progress;

  /// Called on tap (download, continue or redo).
  final VoidCallback? onTap;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Word for each state, shown and read.
  static String stateWord(ModuleCardState state) => switch (state) {
    ModuleCardState.notDownloaded => 'Não baixado',
    ModuleCardState.inProgress => 'Em andamento',
    ModuleCardState.done => 'Concluído',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final (icon, background, foreground, accent) = switch (state) {
      ModuleCardState.notDownloaded => (
        Icons.download,
        scheme.surfaceContainer,
        scheme.onSurface,
        scheme.primary,
      ),
      ModuleCardState.inProgress => (
        Icons.play_circle,
        scheme.surfaceContainer,
        scheme.onSurface,
        scheme.primary,
      ),
      ModuleCardState.done => (
        Icons.check_circle,
        colors.successContainer,
        colors.onSuccessContainer,
        colors.onSuccessContainer,
      ),
    };
    final value = (progress ?? 0).clamp(0.0, 1.0);

    return CardShell(
      background: background,
      border: scheme.outline,
      onTap: onTap,
      focusNode: focusNode,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: SizeTokens.iconLarge, color: accent),
          const SizedBox(width: SpaceTokens.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: foreground,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: foreground,
                    ),
                  ),
                const SizedBox(height: SpaceTokens.xxs),
                Text(
                  state == ModuleCardState.inProgress
                      ? '${stateWord(state)} · ${(value * 100).round()}%'
                      : stateWord(state),
                  style: theme.textTheme.labelLarge?.copyWith(color: accent),
                ),
                if (state == ModuleCardState.inProgress) ...[
                  const SizedBox(height: SpaceTokens.xs),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: const BorderRadius.all(
                        Radius.circular(RadiusTokens.full),
                      ),
                      child: LinearProgressIndicator(
                        value: value,
                        minHeight: SizeTokens.progressBar,
                        color: scheme.primary,
                        backgroundColor: scheme.surfaceContainerHigh,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
