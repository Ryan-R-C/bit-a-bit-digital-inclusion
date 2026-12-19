import 'package:material_ui/material_ui.dart';

import '../generated/tokens.g.dart';
import 'focus_ring.dart';

/// Variants of [AppButton].
enum AppButtonVariant {
  /// Principal: filled with `primary`.
  filled,

  /// Secundário: `primary` 2 dp border, no fill.
  outlined,

  /// Texto: no border, no fill.
  text,
}

/// The design system's button: 56 dp minimum height, 12 dp corners, label
/// that wraps at large text sizes and a readable disabled state (solid
/// colors at 4.5:1 or more, never opacity).
class AppButton extends StatelessWidget {
  /// Creates an [AppButton].
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.filled,
    this.icon,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Visible label, also read by screen readers.
  final String label;

  /// Called on tap; null disables the button.
  final VoidCallback? onPressed;

  /// Which variant this is.
  final AppButtonVariant variant;

  /// Optional decorative icon before [label].
  final IconData? icon;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    WidgetStateProperty<Color> colors(Color enabled, Color disabled) =>
        WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.disabled) ? disabled : enabled,
        );

    const transparent = Color(0x00000000);
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.filled => (
        colors(scheme.primary, scheme.surfaceContainerHigh),
        colors(scheme.onPrimary, scheme.onSurfaceVariant),
        null,
      ),
      AppButtonVariant.outlined => (
        colors(transparent, transparent),
        colors(scheme.primary, scheme.onSurfaceVariant),
        WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? scheme.onSurfaceVariant
                : scheme.primary,
            width: BorderWidthTokens.selected,
          ),
        ),
      ),
      AppButtonVariant.text => (
        colors(transparent, transparent),
        colors(scheme.primary, scheme.onSurfaceVariant),
        null,
      ),
    };

    final style = ButtonStyle(
      backgroundColor: background,
      foregroundColor: foreground,
      side: border,
      overlayColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.pressed)
            ? foreground.resolve(states).withValues(alpha: 0.12)
            : transparent,
      ),
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: const WidgetStatePropertyAll(
        Size(SizeTokens.touchTarget, SizeTokens.touchTargetComfortable),
      ),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: SpaceTokens.lg,
          vertical: SpaceTokens.sm,
        ),
      ),
      tapTargetSize: MaterialTapTargetSize.padded,
      textStyle: WidgetStatePropertyAll(theme.textTheme.labelLarge),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(RadiusTokens.md)),
        ),
      ),
    );

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: SizeTokens.icon),
          const SizedBox(width: SpaceTokens.xs),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );

    return AppFocusable(
      radius: RadiusTokens.md,
      focusNode: focusNode,
      builder: (context, node) => switch (variant) {
        AppButtonVariant.filled => FilledButton(
          onPressed: onPressed,
          focusNode: node,
          autofocus: autofocus,
          style: style,
          child: child,
        ),
        AppButtonVariant.outlined => OutlinedButton(
          onPressed: onPressed,
          focusNode: node,
          autofocus: autofocus,
          style: style,
          child: child,
        ),
        AppButtonVariant.text => TextButton(
          onPressed: onPressed,
          focusNode: node,
          autofocus: autofocus,
          style: style,
          child: child,
        ),
      },
    );
  }
}
