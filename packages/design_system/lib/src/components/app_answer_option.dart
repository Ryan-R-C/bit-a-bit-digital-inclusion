import 'package:design_system/app_colors.dart';
import 'package:design_system/src/components/focus_ring.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// States an [AppAnswerOption] can be in.
enum AnswerOptionState { normal, selected, correct, notYet, disabled }

/// One answer option of an exercise: 56 dp tall at minimum, 12 dp corner,
/// its state always said in a word (plus an icon and a color, never color
/// alone).
///
/// Borders: normal `outline` 1 dp on `surface`; selected `primary` 2 dp
/// with a check and *no* fill; correct `successContainer` bg + `success`
/// 2 dp; "not yet" `errorContainer` + `error` 2 dp; disabled
/// `onSurfaceVariant` text and border on `surfaceContainer`, `onTap: null`.
///
/// The whole option is one semantics node: `MergeSemantics` over a custom
/// [Semantics] carrying the pt-BR state word as a suffix, so a screen
/// reader hears "Opção A. Selecionada" once, not twice.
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

  /// The visible option text (e.g. "Opção A").
  final String label;

  /// Current state of the option.
  final AnswerOptionState state;

  /// Called when tapped; ignored while [state] is [AnswerOptionState.disabled].
  final VoidCallback? onPressed;

  /// Optional external focus node shared with the focus ring.
  final FocusNode? focusNode;

  /// Whether to request focus on insertion.
  final bool autofocus;

  bool get _disabled => state == AnswerOptionState.disabled;

  String get _stateWord {
    switch (state) {
      case AnswerOptionState.normal:
        return '';
      case AnswerOptionState.selected:
        return ' Selecionada';
      case AnswerOptionState.correct:
        return ' Certa';
      case AnswerOptionState.notYet:
        return ' Ainda não';
      case AnswerOptionState.disabled:
        return ' Indisponível';
    }
  }

  bool get _isSelected =>
      state == AnswerOptionState.selected || state == AnswerOptionState.correct;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ext = AppColors.of(context);

    final (Color bg, Color fg, Color borderColor, double borderWidth) =
        switch (state) {
          AnswerOptionState.normal =>
            (cs.surface, cs.onSurface, cs.outline, BorderWidthTokens.defaultWidth),
          AnswerOptionState.selected =>
            (cs.surface, cs.onSurface, cs.primary, BorderWidthTokens.selected),
          AnswerOptionState.correct =>
            (ext.successContainer, ext.onSuccessContainer, ext.success, BorderWidthTokens.selected),
          AnswerOptionState.notYet =>
            (cs.errorContainer, cs.onErrorContainer, cs.error, BorderWidthTokens.selected),
          AnswerOptionState.disabled =>
            (cs.surfaceContainer, cs.onSurfaceVariant, cs.onSurfaceVariant, BorderWidthTokens.defaultWidth),
        };

    final (IconData? icon, Color? iconColor) = switch (state) {
      AnswerOptionState.normal => (null, null),
      AnswerOptionState.selected => (Icons.check, cs.primary),
      AnswerOptionState.correct => (Icons.check_circle, ext.onSuccessContainer),
      AnswerOptionState.notYet => (Icons.refresh, cs.onErrorContainer),
      AnswerOptionState.disabled => (null, null),
    };

    final semanticsLabel = _isSelected ? '$label$_stateWord' : '$label$_stateWord';

    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: _isSelected,
        enabled: !_disabled,
        label: semanticsLabel,
        child: AppFocusRingWrapper(
          radius: RadiusTokens.md,
          focusNode: focusNode,
          child: (context, node) => Material(
            color: Colors.transparent,
            child: InkWell(
              focusNode: node,
              autofocus: autofocus,
              onTap: _disabled ? null : onPressed,
              borderRadius: BorderRadius.circular(RadiusTokens.md),
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: SizeTokens.touchTargetComfortable,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: SpaceTokens.md,
                  vertical: SpaceTokens.sm,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  border: Border.all(color: borderColor, width: borderWidth),
                  borderRadius: BorderRadius.circular(RadiusTokens.md),
                ),
                child: Row(
                  children: [
                    if (icon != null) ...[
                      ExcludeSemantics(
                        child: Icon(icon, size: SizeTokens.icon, color: iconColor),
                      ),
                      const SizedBox(width: SpaceTokens.sm),
                    ],
                    Expanded(
                      child: Text(
                        label,
                        style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
