import 'package:design_system/app_colors.dart';
import 'package:design_system/src/components/focus_ring.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// States of a lesson card (RN-27).
enum LessonCardState { available, done, blocked }

/// Card that represents a lesson inside a module.
///
/// State 1: `available` — `surfaceContainer` bg, play icon, `72 dp` min height,
/// tap goes to lesson.
///
/// State 2: `done` — `successContainer` bg, `onSuccessContainer` text,
/// check icon, no tap (fully consumed).
///
/// State 3: `blocked` — `surface` bg, all text `onSurfaceVariant`, lock
/// icon, NO tap regardless of callback, semantics announced but disabled.
class AppLessonCard extends StatelessWidget {
  /// Creates an [AppLessonCard].
  const AppLessonCard({
    required this.title,
    this.subtitle,
    required this.state,
    this.onTap,
    this.focusNode,
    super.key,
  });

  /// Lesson title.
  final String title;

  /// Optional subtitle (e.g. author or tagline).
  final String? subtitle;

  /// Current availability state per RN-27.
  final LessonCardState state;

  /// Tappable only when [state] is [LessonCardState.available].
  final VoidCallback? onTap;

  /// Optional external focus node.
  final FocusNode? focusNode;

  bool get _tappable => state == LessonCardState.available;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ext = AppColors.of(context);

    final Color bg;
    final Color iconColor;
    final IconData icon;
    final Color textColor;

    switch (state) {
      case LessonCardState.available:
        bg = cs.surfaceContainer;
        iconColor = cs.onSurface;
        icon = Icons.play_circle_outline;
        textColor = cs.onSurface;
      case LessonCardState.done:
        bg = ext.successContainer;
        iconColor = ext.onSuccessContainer;
        icon = Icons.check_circle;
        textColor = ext.onSuccessContainer;
      case LessonCardState.blocked:
        bg = cs.surface;
        iconColor = cs.onSurfaceVariant;
        icon = Icons.lock;
        textColor = cs.onSurfaceVariant;
    }

    return AppFocusRingWrapper(
      radius: SizeTokens.md,
      focusNode: focusNode,
      child: (context, node) => Semantics(
        button: _tappable,
        enabled: _tappable,
        label: '$title. ${_stateWord(context)}',
        child: InkWell(
          focusNode: node,
          onTap: _tappable ? onTap : null,
          borderRadius: BorderRadius.circular(SizeTokens.md),
          child: Container(
            constraints: const BoxConstraints(minHeight: SizeTokens.lessonMinHeight),
            padding: const EdgeInsets.all(SpaceTokens.md),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(SizeTokens.md)),
            child: Row(
              children: [
                Icon(icon, size: SizeTokens.icon, color: iconColor),
                const SizedBox(width: SpaceTokens.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title,
                          style: theme.textTheme.titleMedium?.copyWith(color: textColor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      if (subtitle != null) ...[
                        const SizedBox(height: SpaceTokens.xxs),
                        Text(subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(color: textColor),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _stateWord(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return switch (state) {
      LessonCardState.available => 'Disponível',
      LessonCardState.done => 'Concluída',
      LessonCardState.blocked => 'Bloqueada',
    };
  }
}