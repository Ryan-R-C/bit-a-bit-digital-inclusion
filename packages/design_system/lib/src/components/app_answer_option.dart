import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';
import 'focus_ring.dart';

/// States of [AppAnswerOption].
enum AnswerOptionState {
  /// Not chosen.
  normal,

  /// Chosen, not yet confirmed.
  selected,

  /// Confirmed and right.
  correct,

  /// Confirmed and not right: "Ainda não", never "Errado".
  notYet,

  /// Not available.
  disabled,
}

/// One answer option of a challenge: 56 dp minimum height, 12 dp corners,
/// and a state that never depends on color alone (border width, icon and,
/// after confirming, a written word).
class AppAnswerOption extends StatelessWidget {
  /// Creates an [AppAnswerOption].
  const AppAnswerOption({
    required this.label,
    required this.state,
    this.onPressed,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// The option text.
  final String label;

  /// Current state.
  final AnswerOptionState state;

  /// Called on tap; ignored when [state] is [AnswerOptionState.disabled].
  final VoidCallback? onPressed;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Word shown and read for the confirmed states.
  static const correctWord = 'Certo';

  /// Word shown and read for a not-yet-right answer.
  static const notYetWord = 'Ainda não';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final enabled = state != AnswerOptionState.disabled && onPressed != null;

    final (background, foreground, border, borderWidth) = switch (state) {
      AnswerOptionState.normal => (
        scheme.surface,
        scheme.onSurface,
        scheme.outline,
        BorderWidthTokens.standard,
      ),
      AnswerOptionState.selected => (
        scheme.surface,
        scheme.onSurface,
        scheme.primary,
        BorderWidthTokens.selected,
      ),
      AnswerOptionState.correct => (
        colors.successContainer,
        colors.onSuccessContainer,
        colors.success,
        BorderWidthTokens.selected,
      ),
      AnswerOptionState.notYet => (
        colors.notYetContainer,
        colors.onNotYetContainer,
        colors.notYet,
        BorderWidthTokens.selected,
      ),
      AnswerOptionState.disabled => (
        scheme.surfaceContainer,
        scheme.onSurfaceVariant,
        scheme.onSurfaceVariant,
        BorderWidthTokens.standard,
      ),
    };

    final (icon, word) = switch (state) {
      AnswerOptionState.normal => (Icons.radio_button_unchecked, null),
      AnswerOptionState.selected => (Icons.radio_button_checked, null),
      AnswerOptionState.correct => (Icons.check_circle, correctWord),
      AnswerOptionState.notYet => (Icons.replay, notYetWord),
      AnswerOptionState.disabled => (Icons.radio_button_unchecked, null),
    };

    final shape = RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(RadiusTokens.md)),
      side: BorderSide(color: border, width: borderWidth),
    );

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: state == AnswerOptionState.selected,
        inMutuallyExclusiveGroup: true,
        child: AppFocusable(
          radius: RadiusTokens.md,
          focusNode: focusNode,
          builder: (context, node) => Material(
            color: background,
            shape: shape,
            child: InkWell(
              focusNode: node,
              autofocus: autofocus,
              canRequestFocus: enabled,
              onTap: enabled ? onPressed : null,
              customBorder: shape,
              focusColor: const Color(0x00000000),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SizeTokens.touchTargetComfortable,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SpaceTokens.md,
                    vertical: SpaceTokens.sm,
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: SizeTokens.icon, color: foreground),
                      const SizedBox(width: SpaceTokens.sm),
                      Expanded(
                        child: Text(
                          label,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ),
                      if (word != null) ...[
                        const SizedBox(width: SpaceTokens.sm),
                        Text(
                          word,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
