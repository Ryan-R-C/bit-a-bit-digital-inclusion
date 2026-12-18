import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';
import 'card_shell.dart';

/// States of [AppLessonCard].
enum LessonCardState {
  /// Open to do.
  available,

  /// Done; can be redone.
  done,

  /// Waiting for the previous lesson (RN-27).
  blocked,
}

/// A lesson inside a module: 72 dp minimum height, its state in words, and
/// no action while blocked (RN-27), saying what opens it.
class AppLessonCard extends StatelessWidget {
  /// Creates an [AppLessonCard].
  const AppLessonCard({
    required this.title,
    required this.state,
    this.subtitle,
    this.onTap,
    this.focusNode,
    super.key,
  });

  /// Lesson title.
  final String title;

  /// Optional detail (e.g. "Lição 2 · 10 min").
  final String? subtitle;

  /// Current state.
  final LessonCardState state;

  /// Called on tap; ignored while [LessonCardState.blocked].
  final VoidCallback? onTap;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Word for each state, shown and read.
  static String stateWord(LessonCardState state) => switch (state) {
    LessonCardState.available => 'Disponível',
    LessonCardState.done => 'Concluída',
    LessonCardState.blocked => 'Bloqueada: conclua a lição anterior',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final (icon, background, foreground, accent) = switch (state) {
      LessonCardState.available => (
        Icons.play_circle,
        scheme.surfaceContainer,
        scheme.onSurface,
        scheme.primary,
      ),
      LessonCardState.done => (
        Icons.check_circle,
        colors.successContainer,
        colors.onSuccessContainer,
        colors.onSuccessContainer,
      ),
      LessonCardState.blocked => (
        Icons.lock,
        scheme.surface,
        scheme.onSurfaceVariant,
        scheme.onSurfaceVariant,
      ),
    };

    return CardShell(
      background: background,
      border: scheme.outline,
      onTap: state == LessonCardState.blocked ? null : onTap,
      focusNode: focusNode,
      child: Row(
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
                Text(
                  stateWord(state),
                  style: theme.textTheme.bodySmall?.copyWith(color: accent),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
