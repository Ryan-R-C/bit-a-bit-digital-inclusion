import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../generated/tokens.g.dart';
import 'focus_ring.dart';

/// The design system's text field (class code, nickname): filled, 8 dp
/// corners, a label that stays visible above the text, and an error message
/// in words that screen readers announce.
class AppTextField extends StatelessWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    required this.labelText,
    this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
    this.focusNode,
    this.autofocus = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.maxLength,
    this.buildCounter,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.obscureText = false,
    this.autofillHints = const [],
    super.key,
  });

  /// Label above the field, also read by screen readers.
  final String labelText;

  /// Controller of the text.
  final TextEditingController? controller;

  /// Example shown while empty (e.g. `ABC-234`).
  final String? hintText;

  /// Guidance below the field, shown in full at any text size.
  final String? helperText;

  /// Error below the field; replaces [helperText] while not null.
  final String? errorText;

  /// Called on each change.
  final ValueChanged<String>? onChanged;

  /// Called when the keyboard action is pressed.
  final ValueChanged<String>? onSubmitted;

  /// Whether the field accepts input.
  final bool enabled;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Keyboard type.
  final TextInputType? keyboardType;

  /// Keyboard action button.
  final TextInputAction? textInputAction;

  /// Automatic capitalization.
  final TextCapitalization textCapitalization;

  /// Input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Maximum length.
  final int? maxLength;

  /// Builds the character counter below the field; without it none is shown.
  final InputCounterWidgetBuilder? buildCounter;

  /// Whether to autocorrect.
  final bool autocorrect;

  /// Whether to show keyboard suggestions.
  final bool enableSuggestions;

  /// Whether to hide what is typed (passwords).
  final bool obscureText;

  /// What the platform may autofill here (see [AutofillHints]).
  final List<String> autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(RadiusTokens.sm)),
      borderSide: BorderSide(color: color, width: width),
    );

    final decoration = InputDecoration(
      labelText: labelText,
      hintText: hintText,
      // A widget, not `helperText`: that one always has a line cap (null is
      // one line), and guidance must never end in "…" with large text.
      helper: helperText == null
          ? null
          : Text(
              helperText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
      errorText: errorText,
      errorMaxLines: 4,
      // An empty text also hides the counter [buildCounter] would build.
      counterText: buildCounter == null ? '' : null,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      filled: true,
      fillColor: enabled
          ? scheme.surfaceContainerHigh
          : scheme.surfaceContainer,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: SpaceTokens.md,
        vertical: SpaceTokens.md,
      ),
      enabledBorder: border(scheme.outline, BorderWidthTokens.standard),
      focusedBorder: border(scheme.primary, BorderWidthTokens.selected),
      errorBorder: border(scheme.error, BorderWidthTokens.selected),
      focusedErrorBorder: border(scheme.error, BorderWidthTokens.selected),
      disabledBorder: border(
        scheme.onSurfaceVariant,
        BorderWidthTokens.standard,
      ),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
      ),
      floatingLabelStyle: theme.textTheme.labelLarge?.copyWith(
        color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
      ),
      hintStyle: theme.textTheme.bodyMedium?.copyWith(
        color: scheme.onSurfaceVariant,
      ),
      errorStyle: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
    );

    return AppFocusable(
      radius: RadiusTokens.sm,
      focusNode: focusNode,
      builder: (context, node) => TextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        enabled: enabled,
        focusNode: node,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        inputFormatters: inputFormatters,
        maxLength: maxLength,
        buildCounter: buildCounter,
        autocorrect: autocorrect,
        enableSuggestions: enableSuggestions,
        obscureText: obscureText,
        autofillHints: autofillHints,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: enabled ? scheme.onSurface : scheme.onSurfaceVariant,
        ),
        decoration: decoration,
      ),
    );
  }
}
