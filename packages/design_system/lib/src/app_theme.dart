import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'generated/tokens.g.dart';

/// Light and dark themes of the app, built only from the design tokens.
abstract final class AppTheme {
  /// Family declared in the package's `pubspec.yaml`.
  static const fontFamily = 'Atkinson Hyperlegible Next';

  /// Package that bundles [fontFamily].
  static const fontPackage = 'design_system';

  /// Light theme.
  static ThemeData light() =>
      _build(_scheme(Brightness.light), AppColors.light);

  /// Dark theme.
  static ThemeData dark() => _build(_scheme(Brightness.dark), AppColors.dark);

  /// A [TextStyle] for [token] in the bundled font. The weight is set on the
  /// `wght` axis too, because a variable font may ignore `fontWeight` alone.
  static TextStyle textStyle(TextStyleToken token, {Color? color}) => TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: token.fontSize,
    // Nearest named weight; the exact value goes on the wght axis below.
    fontWeight: FontWeight.values.reduce(
      (a, b) =>
          (a.value - token.fontWeight).abs() <=
              (b.value - token.fontWeight).abs()
          ? a
          : b,
    ),
    fontVariations: [FontVariation.weight(token.fontWeight.toDouble())],
    letterSpacing: token.letterSpacing,
    height: token.lineHeight,
    color: color,
  );

  static ColorScheme _scheme(Brightness brightness) {
    final dark = brightness == Brightness.dark;
    Color pick(int light, int darkValue) => Color(dark ? darkValue : light);
    return ColorScheme(
      brightness: brightness,
      primary: pick(LightColors.primary, DarkColors.primary),
      onPrimary: pick(LightColors.onPrimary, DarkColors.onPrimary),
      primaryContainer: pick(
        LightColors.primaryContainer,
        DarkColors.primaryContainer,
      ),
      onPrimaryContainer: pick(
        LightColors.onPrimaryContainer,
        DarkColors.onPrimaryContainer,
      ),
      secondary: pick(LightColors.reward, DarkColors.reward),
      onSecondary: pick(LightColors.onReward, DarkColors.onReward),
      secondaryContainer: pick(
        LightColors.rewardContainer,
        DarkColors.rewardContainer,
      ),
      onSecondaryContainer: pick(
        LightColors.onRewardContainer,
        DarkColors.onRewardContainer,
      ),
      tertiary: pick(LightColors.success, DarkColors.success),
      onTertiary: pick(LightColors.onSuccess, DarkColors.onSuccess),
      tertiaryContainer: pick(
        LightColors.successContainer,
        DarkColors.successContainer,
      ),
      onTertiaryContainer: pick(
        LightColors.onSuccessContainer,
        DarkColors.onSuccessContainer,
      ),
      error: pick(LightColors.error, DarkColors.error),
      onError: pick(LightColors.onError, DarkColors.onError),
      errorContainer: pick(
        LightColors.errorContainer,
        DarkColors.errorContainer,
      ),
      onErrorContainer: pick(
        LightColors.onErrorContainer,
        DarkColors.onErrorContainer,
      ),
      surface: pick(LightColors.surface, DarkColors.surface),
      onSurface: pick(LightColors.onSurface, DarkColors.onSurface),
      onSurfaceVariant: pick(
        LightColors.onSurfaceVariant,
        DarkColors.onSurfaceVariant,
      ),
      surfaceContainerLowest: pick(LightColors.surface, DarkColors.surface),
      surfaceContainerLow: pick(LightColors.surface, DarkColors.surface),
      surfaceContainer: pick(
        LightColors.surfaceContainer,
        DarkColors.surfaceContainer,
      ),
      surfaceContainerHigh: pick(
        LightColors.surfaceContainerHigh,
        DarkColors.surfaceContainerHigh,
      ),
      surfaceContainerHighest: pick(
        LightColors.surfaceContainerHigh,
        DarkColors.surfaceContainerHigh,
      ),
      outline: pick(LightColors.outline, DarkColors.outline),
      outlineVariant: pick(
        LightColors.outlineVariant,
        DarkColors.outlineVariant,
      ),
      inverseSurface: pick(LightColors.onSurface, DarkColors.onSurface),
      onInverseSurface: pick(LightColors.surface, DarkColors.surface),
      inversePrimary: pick(DarkColors.primary, LightColors.primary),
      surfaceTint: const Color(0x00000000),
    );
  }

  static TextTheme _textTheme(ColorScheme scheme) {
    TextStyle style(TextStyleToken token) =>
        textStyle(token, color: scheme.onSurface);
    return TextTheme(
      displayLarge: style(TypographyTokens.display),
      headlineLarge: style(TypographyTokens.headline),
      titleLarge: style(TypographyTokens.title),
      titleMedium: style(TypographyTokens.titleSmall),
      bodyLarge: style(TypographyTokens.bodyLarge),
      bodyMedium: style(TypographyTokens.body),
      labelLarge: style(TypographyTokens.label),
      bodySmall: style(TypographyTokens.caption),
    );
  }

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    final textTheme = _textTheme(scheme);
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      textTheme: textTheme,
      fontFamily: fontFamily,
      package: fontPackage,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [colors],
      // Focus is shown by the 3 dp outer ring, not by a tinted overlay.
      focusColor: const Color(0x00000000),
      iconTheme: IconThemeData(color: scheme.onSurface, size: SizeTokens.icon),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.surfaceContainerHigh,
        linearMinHeight: SizeTokens.progressBar,
      ),
    );
  }
}
