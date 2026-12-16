import 'package:design_system/app_colors.dart';
import 'package:design_system/src/components/focus_ring.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// States of a module card.
enum ModuleCardState { notDownloaded, inProgress, done }

/// Card that represents a module in the learning flow.
///
/// State 1: `notDownloaded` — 72 dp min, `surfaceContainer` bg, play icon,
/// tap goes to download screen.
///
/// State 2: `inProgress` — `primaryContainer` bg, `onPrimaryContainer`
/// text, optional progress bar, play icon, tap goes to lesson list.
///
/// State 3: `done` — `successContainer` bg, `onSuccessContainer` text,
/// check icon, no tap (fully consumed).
class AppModuleCard extends StatelessWidget {
  /// Creates an [AppModuleCard].
  const AppModuleCard({
    required this.title,
    this.subtitle,
    required this.state,
    this.progress,
    this.onTap,
    this.focusNode,
    super.key,
  });

  /// Module name.
  final String title;

  /// Optional subtitle (e.g. author or tagline).
  final String? subtitle;

  /// Current download/learning state.
  final ModuleCardState state;

  /// Optional progress for `inProgress`.
  final double? progress;

  /// Tappable only when [state] is [ModuleCardState.notDownloaded] or
  /// [ModuleCardState.inProgress].
  final VoidCallback? onTap;

  /// Optional external focus node.
  final FocusNode? focusNode;

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ext = AppColors.of(context);

    return switch (state) {
      ModuleCardState.notDownloaded => _NotDownloaded(
          title: title,
          subtitle: subtitle,
          onTap: onTap,
          focusNode: focusNode,
        ),
      ModuleCardState.inProgress => _InProgress(
          title: title,
          subtitle: subtitle,
          progress: progress,
          onTap: onTap,
          focusNode: focusNode,
          color: cs.primaryContainer,
          textColor: cs.onPrimaryContainer,
        ),
      ModuleCardState.done => _Done(
          title: title,
          subtitle: subtitle,
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return AppFocusRingWrapper(
      radius: RadiusTokens.lg,
      focusNode: focusNode,
      child: (context, node) => InkWell(
        focusNode: node,
        onTap: state == ModuleCardState.done ? null : onTap,
        borderRadius: BorderRadius.circular(RadiusTokens.lg),
        child: Semantics(
          button: state != ModuleCardState.done,
          label: '$title. ${state.name.titleCase()}.',
          child: Container(
            padding: const EdgeInsets.all(SpaceTokens.md),
            decoration: BoxDecoration(
              color: _bgColor(context),
              borderRadius: BorderRadius.circular(RadiusTokens.lg),
            ),
            child: _buildContent(context),
          ),
        ),
      ),
    );
  }

  Color _bgColor(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ext = AppColors.of(context);

    return switch (state) {
      ModuleCardState.notDownloaded => cs.surfaceContainer,
      ModuleCardState.inProgress => cs.primaryContainer,
      ModuleCardState.done => ext.successContainer,
    };
  }
}

class _NotDownloaded extends StatelessWidget {
  const _NotDownloaded({
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.focusNode,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.download, size: SizeTokens.icon),
            const SizedBox(width: SpaceTokens.xs),
            Expanded(
              child: Text(title,
                  style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: SpaceTokens.xxs),
          Text(subtitle!, style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _InProgress extends StatelessWidget {
  const _InProgress({
    required this.title,
    required this.subtitle,
    required this.progress,
    required this.onTap,
    required this.focusNode,
    required this.color,
    required this.textColor,
  });

  final String title;
  final String? subtitle;
  final double? progress;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.play_arrow, size: SizeTokens.icon),
            const SizedBox(width: SpaceTokens.xs),
            Expanded(
              child: Text(title,
                  style: theme.textTheme.titleMedium?.copyWith(color: textColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
        if (progress != null) ...[
          const SizedBox(height: SpaceTokens.sm),
          SizedBox(
            height: 8,
            child: LinearProgressIndicator(
              value: progress,
              borderRadius: BorderRadius.circular(RadiusTokens.full),
              color: color,
            ),
          ),
        ],
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.title, required this.subtitle});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        const Icon(Icons.check_circle, size: SizeTokens.icon),
        const SizedBox(width: SpaceTokens.xs),
        Expanded(
          child: Text(title,
              style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

extension on ModuleCardState {
  String titleCase() => switch (this) {
        ModuleCardState.notDownloaded => 'Não baixado',
        ModuleCardState.inProgress => 'Em andamento',
        ModuleCardState.done => 'Concluído',
      };
}