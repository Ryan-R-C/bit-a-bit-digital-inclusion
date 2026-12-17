import 'package:design_system/app_colors.dart';
import 'package:design_system/src/components/focus_ring.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Variants of an [AppButton].
enum AppButtonVariant { filled, outlined, text }

/// The design system's button: a real Material button (filled/outlined/
/// text) sized for a 56 dp minimum height and a 12 dp corner, with readable
/// disabled colors painted through `WidgetStateProperty.resolveWith` — no
/// opacity tricks, so a disabled button still clears 4.5:1.
///
/// The focus ring is drawn *outside* the button edge (see [AppFocusRing]) by
/// [AppFocusRingWrapper]; when an external [focusNode] is passed, the same
/// node drives that ring and the button.
class AppButton extends StatelessWidget {
  /// Creates an [AppButton].
  const AppButton({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Visible label (also the button's semantics label).
  final String label;

  /// Called when pressed; null paints the disabled look and semantics.
  final VoidCallback? onPressed;

  /// Which material button this is.
  final AppButtonVariant variant;

  /// Optional leading material icon, shown before [label].
  final IconData? icon;

  /// Optional external focus node shared with the focus ring.
  final FocusNode? focusNode;

  /// Whether to request focus on insertion.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final disabledFg = cs.onSurfaceVariant;
    final disabledBg = cs.surfaceContainerHigh;
    final labelStyle = theme.textTheme.labelLarge;

    WidgetStateProperty<Color?> resolved(
      Color enabled,
      Color disabled,
    ) => WidgetStateProperty.resolveWith<Color?>((states) =>
        states.contains(WidgetState.disabled) ? disabled : enabled);

    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(
        Size(88, SizeTokens.touchTargetComfortable),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.md),
          side: variant == AppButtonVariant.outlined
              ? BorderSide(color: cs.onSurfaceVariant, width: 1)
              : BorderSide.none,
        ),
      ),
      textStyle: WidgetStatePropertyAll(labelStyle),
      textAlign: TextAlign.center,
    );

    final ButtonStyle variantStyle;
    switch (variant) {
      case AppButtonVariant.filled:
        variantStyle = style.copyWith(
          backgroundColor: resolved(cs.primary, disabledBg),
          foregroundColor: resolved(cs.onPrimary, disabledFg),
        );
      case AppButtonVariant.outlined:
        variantStyle = style.copyWith(
          backgroundColor: resolved(Colors.transparent, disabledBg),
          foregroundColor: resolved(cs.onSurface, disabledFg),
          side: WidgetStateProperty.resolveWith<BorderSide?>((states) =>
              BorderSide(
                color: states.contains(WidgetState.disabled)
                    ? cs.onSurfaceVariant
                    : cs.primary,
                width: BorderWidthTokens.selected,
              )),
        );
      case AppButtonVariant.text:
        variantStyle = style.copyWith(
          backgroundColor: resolved(Colors.transparent, Colors.transparent),
          foregroundColor: resolved(cs.primary, disabledFg),
        );
    }

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          ExcludeSemantics(child: Icon(icon)),
          const SizedBox(width: SpaceTokens.xs),
        ],
        Flexible(child: Text(label, softWrap: true, textAlign: TextAlign.center)),
      ],
    );

    Widget button(FocusNode node) {
      switch (variant) {
        case AppButtonVariant.filled:
          return FilledButton(
            onPressed: onPressed,
            focusNode: node,
            autofocus: autofocus,
            style: variantStyle,
            child: child,
          );
        case AppButtonVariant.outlined:
          return OutlinedButton(
            onPressed: onPressed,
            focusNode: node,
            autofocus: autofocus,
            style: variantStyle,
            child: child,
          );
        case AppButtonVariant.text:
          return TextButton(
            onPressed: onPressed,
            focusNode: node,
            autofocus: autofocus,
            style: variantStyle,
            child: child,
          );
      }
    }

    return AppFocusRingWrapper(
      radius: RadiusTokens.md,
      focusNode: focusNode,
      child: (context, node) => button(node),
    );
  }
}
