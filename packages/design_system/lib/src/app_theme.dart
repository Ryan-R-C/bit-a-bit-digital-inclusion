import 'package:material_ui/material_ui.dart';

import 'generated/tokens.g.dart';

/// Extension for colors that don't fit in [ColorScheme].
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({required this.focus});

  final Color focus;

  @override
  AppColors copyWith({Color? focus}) => AppColors(focus: focus ?? this.focus);

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(focus: Color.lerp(focus, other.focus, t)!);
  }
}

/// Light and dark themes of the app, built from design tokens.
abstract final class AppTheme {
  static const String _fontFamily = 'AtkinsonHyperlegibleNext';

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: Color(isLight ? LightColors.primary : DarkColors.primary),
      onPrimary: Color(isLight ? LightColors.onPrimary : DarkColors.onPrimary),
      primaryContainer: Color(
        isLight ? LightColors.primaryContainer : DarkColors.primaryContainer,
      ),
      onPrimaryContainer: Color(
        isLight
            ? LightColors.onPrimaryContainer
            : DarkColors.onPrimaryContainer,
      ),
      secondary: Color(isLight ? LightColors.reward : DarkColors.reward),
      onSecondary: Color(isLight ? LightColors.onReward : DarkColors.onReward),
      secondaryContainer: Color(
        isLight ? LightColors.rewardContainer : DarkColors.rewardContainer,
      ),
      onSecondaryContainer: Color(
        isLight ? LightColors.onRewardContainer : DarkColors.onRewardContainer,
      ),
      tertiary: Color(isLight ? LightColors.success : DarkColors.success),
      onTertiary: Color(isLight ? LightColors.onSuccess : DarkColors.onSuccess),
      tertiaryContainer: Color(
        isLight ? LightColors.successContainer : DarkColors.successContainer,
      ),
      onTertiaryContainer: Color(
        isLight
            ? LightColors.onSuccessContainer
            : DarkColors.onSuccessContainer,
      ),
      error: Color(isLight ? LightColors.error : DarkColors.error),
      onError: Color(isLight ? LightColors.onError : DarkColors.onError),
      errorContainer: Color(
        isLight ? LightColors.errorContainer : DarkColors.errorContainer,
      ),
      onErrorContainer: Color(
        isLight ? LightColors.onErrorContainer : DarkColors.onErrorContainer,
      ),
      surface: Color(isLight ? LightColors.surface : DarkColors.surface),
      onSurface: Color(isLight ? LightColors.onSurface : DarkColors.onSurface),
      onSurfaceVariant: Color(
        isLight ? LightColors.onSurfaceVariant : DarkColors.onSurfaceVariant,
      ),
      surfaceContainer: Color(
        isLight ? LightColors.surfaceContainer : DarkColors.surfaceContainer,
      ),
      surfaceContainerHigh: Color(
        isLight
            ? LightColors.surfaceContainerHigh
            : DarkColors.surfaceContainerHigh,
      ),
      inverseSurface: Color(isLight ? DarkColors.surface : LightColors.surface),
      inversePrimary: Color(isLight ? DarkColors.primary : LightColors.primary),
      outline: Color(isLight ? LightColors.outline : DarkColors.outline),
      outlineVariant: Color(
        isLight ? LightColors.outlineVariant : DarkColors.outlineVariant,
      ),
    );

    final textTheme = _buildTextTheme(scheme, isLight);
    final focusColor = Color(isLight ? LightColors.focus : DarkColors.focus);

    return ThemeData(
      colorScheme: scheme,
      textTheme: textTheme,
      fontFamily: _fontFamily,
      extensions: <ThemeExtension<dynamic>>[AppColors(focus: focusColor)],
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static TextTheme _buildTextTheme(ColorScheme scheme, bool isLight) {
    final color = isLight
        ? Color(LightColors.onSurface)
        : Color(DarkColors.onSurface);

    // Helper to create a TextStyle from a token with the correct color
    TextStyle styleFromToken(TextStyleToken t, {Color? color}) => TextStyle(
      fontSize: t.fontSize,
      fontWeight: FontWeight(t.fontWeight),
      fontVariations: <FontVariation>[
        FontVariation('wght', t.fontWeight.toDouble()),
      ],
      letterSpacing: t.letterSpacing,
      height: t.lineHeight,
      color: color,
    );

    return TextTheme(
      displayLarge: styleFromToken(TypographyTokens.display, color: color),
      headlineLarge: styleFromToken(TypographyTokens.headline, color: color),
      titleLarge: styleFromToken(TypographyTokens.title, color: color),
      titleMedium: styleFromToken(TypographyTokens.titleSmall, color: color),
      bodyLarge: styleFromToken(TypographyTokens.bodyLarge, color: color),
      bodyMedium: styleFromToken(TypographyTokens.body, color: color),
      labelLarge: styleFromToken(TypographyTokens.label, color: color),
      bodySmall: styleFromToken(TypographyTokens.caption, color: color),
    );
  }
}
