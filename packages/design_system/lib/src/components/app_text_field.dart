import 'package:design_system/src/components/focus_ring.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Both text inputs of the app — "Código da turma" and "Apelido" — are this
/// same field with different `labelText`/`hintText` values; there is no
/// variant enum.
///
/// Filled with `surfaceContainerHigh`, 8 dp corner; the focused border is
/// `primary` at 2 dp; the error border `error` at 2 dp with the message in
/// `caption` at the `error` color, which the framework announces to screen
/// readers through Semantics. The focus ring (when focused) is drawn around
/// the whole field by [AppFocusRingWrapper].
class AppTextField extends StatelessWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    required this.labelText,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.keyboardType,
    this.autocorrect = true,
    this.enableSuggestions = true,
    super.key,
  });

  /// Floating label of the field.
  final String labelText;

  /// Optional controller.
  final TextEditingController? controller;

  /// Placeholder shown while empty.
  final String? hintText;

  /// Helper line below the field.
  final String? helperText;

  /// Error line below the field; announced by the framework.
  final String? errorText;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Whether the field is editable (disabled paints without opacity).
  final bool enabled;

  /// Optional external focus node shared with the focus ring.
  final FocusNode? focusNode;

  /// Whether to request focus on insertion.
  final bool autofocus;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Defaults to true; class-code/apelido call sites pass false.
  final bool autocorrect;

  /// Defaults to true; class-code/apelido call sites pass false.
  final bool enableSuggestions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final decoration = InputDecoration(
      labelText: labelText,
      hintText: hintText,
      helperText: helperText,
      errorText: errorText,
      filled: true,
      fillColor: enabled ? cs.surfaceContainerHigh : cs.surfaceContainer,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.outline, width: BorderWidthTokens.defaultWidth),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.outline, width: BorderWidthTokens.defaultWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.primary, width: BorderWidthTokens.selected),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.error, width: BorderWidthTokens.selected),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.error, width: BorderWidthTokens.selected),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(RadiusTokens.sm),
        borderSide: BorderSide(color: cs.onSurfaceVariant, width: BorderWidthTokens.defaultWidth),
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: enabled ? cs.onSurface : cs.onSurfaceVariant,
      ),
      hintStyle: theme.textTheme.bodyMedium?.copyWith(color: cs.onSurfaceVariant),
      helperStyle: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
      errorStyle: theme.textTheme.bodySmall?.copyWith(color: cs.error),
    );

    return AppFocusRingWrapper(
      radius: RadiusTokens.sm,
      focusNode: focusNode,
      child: (context, node) => TextField(
        controller: controller,
        onChanged: onChanged,
        enabled: enabled,
        focusNode: node,
        autofocus: autofocus,
        keyboardType: keyboardType,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: enabled ? cs.onSurface : cs.onSurfaceVariant,
        ),
        decoration: decoration,
      ),
    );
  }
}
