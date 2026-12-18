// GENERATED CODE - DO NOT MODIFY BY HAND.
// Source: design/tokens/*.json (DTCG).
// Run `dart run tool/generate_tokens.dart` in
// packages/design_system to update it.

/// A text style token: size, weight, letter spacing and line
/// height.
final class TextStyleToken {
  /// Creates a [TextStyleToken].
  const TextStyleToken({
    required this.fontSize,
    required this.fontWeight,
    required this.letterSpacing,
    required this.lineHeight,
  });

  /// Font size in logical pixels.
  final double fontSize;

  /// Weight on the `wght` axis (100 to 900).
  final int fontWeight;

  /// Letter spacing in logical pixels.
  final double letterSpacing;

  /// Line height as a multiple of [fontSize].
  final double lineHeight;
}

/// A shadow token.
final class ElevationToken {
  /// Creates an [ElevationToken].
  const ElevationToken({
    required this.color,
    required this.offsetY,
    required this.blur,
    required this.spread,
  });

  /// Shadow color as ARGB.
  final int color;

  /// Vertical offset in logical pixels.
  final double offsetY;

  /// Blur radius in logical pixels.
  final double blur;

  /// Spread in logical pixels.
  final double spread;
}

/// Colors of the light theme, as ARGB.
abstract final class LightColors {
  /// `color.error` (#9E3707).
  static const error = 0xFF9E3707;

  /// `color.errorContainer` (#FFE9CF).
  static const errorContainer = 0xFFFFE9CF;

  /// `color.focus` (#6A2C9E).
  static const focus = 0xFF6A2C9E;

  /// `color.onError` (#FFFFFF).
  static const onError = 0xFFFFFFFF;

  /// `color.onErrorContainer` (#4F1A02).
  static const onErrorContainer = 0xFF4F1A02;

  /// `color.onPrimary` (#FFFFFF).
  static const onPrimary = 0xFFFFFFFF;

  /// `color.onPrimaryContainer` (#0A324F).
  static const onPrimaryContainer = 0xFF0A324F;

  /// `color.onReward` (#FFFFFF).
  static const onReward = 0xFFFFFFFF;

  /// `color.onRewardContainer` (#3D2B00).
  static const onRewardContainer = 0xFF3D2B00;

  /// `color.onSuccess` (#FFFFFF).
  static const onSuccess = 0xFFFFFFFF;

  /// `color.onSuccessContainer` (#053A33).
  static const onSuccessContainer = 0xFF053A33;

  /// `color.onSurface` (#15202A).
  static const onSurface = 0xFF15202A;

  /// `color.onSurfaceVariant` (#43515E).
  static const onSurfaceVariant = 0xFF43515E;

  /// `color.outline` (#687685).
  static const outline = 0xFF687685;

  /// `color.outlineVariant` (#C3CDD6).
  static const outlineVariant = 0xFFC3CDD6;

  /// `color.primary` (#1B5E8C).
  static const primary = 0xFF1B5E8C;

  /// `color.primaryContainer` (#D2E5F4).
  static const primaryContainer = 0xFFD2E5F4;

  /// `color.reward` (#7D5800).
  static const reward = 0xFF7D5800;

  /// `color.rewardContainer` (#FBE6A6).
  static const rewardContainer = 0xFFFBE6A6;

  /// `color.success` (#0B6E62).
  static const success = 0xFF0B6E62;

  /// `color.successContainer` (#A3DCE0).
  static const successContainer = 0xFFA3DCE0;

  /// `color.surface` (#F7F9FB).
  static const surface = 0xFFF7F9FB;

  /// `color.surfaceContainer` (#EBF0F5).
  static const surfaceContainer = 0xFFEBF0F5;

  /// `color.surfaceContainerHigh` (#DFE6ED).
  static const surfaceContainerHigh = 0xFFDFE6ED;
}

/// Colors of the dark theme, as ARGB.
abstract final class DarkColors {
  /// `color.error` (#FFA174).
  static const error = 0xFFFFA174;

  /// `color.errorContainer` (#7A3208).
  static const errorContainer = 0xFF7A3208;

  /// `color.focus` (#E2B9FF).
  static const focus = 0xFFE2B9FF;

  /// `color.onError` (#461500).
  static const onError = 0xFF461500;

  /// `color.onErrorContainer` (#FFDCC9).
  static const onErrorContainer = 0xFFFFDCC9;

  /// `color.onPrimary` (#03283F).
  static const onPrimary = 0xFF03283F;

  /// `color.onPrimaryContainer` (#D2E5F4).
  static const onPrimaryContainer = 0xFFD2E5F4;

  /// `color.onReward` (#3A2900).
  static const onReward = 0xFF3A2900;

  /// `color.onRewardContainer` (#FBE6A6).
  static const onRewardContainer = 0xFFFBE6A6;

  /// `color.onSuccess` (#00332D).
  static const onSuccess = 0xFF00332D;

  /// `color.onSuccessContainer` (#C6F1EA).
  static const onSuccessContainer = 0xFFC6F1EA;

  /// `color.onSurface` (#E5ECF2).
  static const onSurface = 0xFFE5ECF2;

  /// `color.onSurfaceVariant` (#B3C0CC).
  static const onSurfaceVariant = 0xFFB3C0CC;

  /// `color.outline` (#8796A4).
  static const outline = 0xFF8796A4;

  /// `color.outlineVariant` (#3A4753).
  static const outlineVariant = 0xFF3A4753;

  /// `color.primary` (#8DC3EA).
  static const primary = 0xFF8DC3EA;

  /// `color.primaryContainer` (#174C72).
  static const primaryContainer = 0xFF174C72;

  /// `color.reward` (#E9C35B).
  static const reward = 0xFFE9C35B;

  /// `color.rewardContainer` (#4D3B09).
  static const rewardContainer = 0xFF4D3B09;

  /// `color.success` (#5FD0C0).
  static const success = 0xFF5FD0C0;

  /// `color.successContainer` (#0B4A42).
  static const successContainer = 0xFF0B4A42;

  /// `color.surface` (#10171E).
  static const surface = 0xFF10171E;

  /// `color.surfaceContainer` (#19222B).
  static const surfaceContainer = 0xFF19222B;

  /// `color.surfaceContainerHigh` (#232E39).
  static const surfaceContainerHigh = 0xFF232E39;
}

/// Text styles (Atkinson Hyperlegible Next).
abstract final class TypographyTokens {
  /// `typography.body`.
  static const body = TextStyleToken(
    fontSize: 16.0,
    fontWeight: 400,
    letterSpacing: 0.0,
    lineHeight: 1.5,
  );

  /// `typography.bodyLarge`.
  static const bodyLarge = TextStyleToken(
    fontSize: 18.0,
    fontWeight: 400,
    letterSpacing: 0.0,
    lineHeight: 1.5,
  );

  /// `typography.caption`.
  static const caption = TextStyleToken(
    fontSize: 14.0,
    fontWeight: 400,
    letterSpacing: 0.0,
    lineHeight: 1.5,
  );

  /// `typography.display`.
  static const display = TextStyleToken(
    fontSize: 32.0,
    fontWeight: 700,
    letterSpacing: 0.0,
    lineHeight: 1.25,
  );

  /// `typography.headline`.
  static const headline = TextStyleToken(
    fontSize: 26.0,
    fontWeight: 700,
    letterSpacing: 0.0,
    lineHeight: 1.3,
  );

  /// `typography.label`.
  static const label = TextStyleToken(
    fontSize: 16.0,
    fontWeight: 700,
    letterSpacing: 0.0,
    lineHeight: 1.25,
  );

  /// `typography.title`.
  static const title = TextStyleToken(
    fontSize: 22.0,
    fontWeight: 700,
    letterSpacing: 0.0,
    lineHeight: 1.3,
  );

  /// `typography.titleSmall`.
  static const titleSmall = TextStyleToken(
    fontSize: 18.0,
    fontWeight: 700,
    letterSpacing: 0.0,
    lineHeight: 1.4,
  );
}

/// Spacing, in logical pixels.
abstract final class SpaceTokens {
  /// `space.lg`.
  static const double lg = 24.0;

  /// `space.md`.
  static const double md = 16.0;

  /// `space.sm`.
  static const double sm = 12.0;

  /// `space.xl`.
  static const double xl = 32.0;

  /// `space.xs`.
  static const double xs = 8.0;

  /// `space.xxl`.
  static const double xxl = 48.0;

  /// `space.xxs`.
  static const double xxs = 4.0;
}

/// Corner radii, in logical pixels.
abstract final class RadiusTokens {
  /// `radius.full`: Barra de progresso, medalha.
  static const double full = 999.0;

  /// `radius.lg`: Cartão e painel.
  static const double lg = 16.0;

  /// `radius.md`: Botão, opção de resposta.
  static const double md = 12.0;

  /// `radius.sm`: Campo de texto, selo.
  static const double sm = 8.0;
}

/// Border widths, in logical pixels.
abstract final class BorderWidthTokens {
  /// `borderWidth.default`.
  static const double standard = 1.0;

  /// `borderWidth.focus`: Anel de foco do teclado, afastado 2 dp do componente.
  static const double focus = 3.0;

  /// `borderWidth.selected`: Opção selecionada, certa ou errada: a borda muda de espessura, não só de cor.
  static const double selected = 2.0;
}

/// Sizes (touch targets, icons, cards, widths), in logical pixels.
abstract final class SizeTokens {
  /// `size.contentMaxWidth`: Largura máxima do texto em telas largas (web e computador do laboratório).
  static const double contentMaxWidth = 720.0;

  /// `size.icon`.
  static const double icon = 24.0;

  /// `size.iconLarge`: Ícone do painel de retorno e da medalha.
  static const double iconLarge = 32.0;

  /// `size.lessonCard`: Altura mínima do cartão de lição e do cartão de módulo; cresce com o texto.
  static const double lessonCard = 72.0;

  /// `size.progressBar`.
  static const double progressBar = 12.0;

  /// `size.touchTarget`: Área de toque mínima de qualquer elemento interativo.
  static const double touchTarget = 48.0;

  /// `size.touchTargetComfortable`: Altura de botões principais e de opções de resposta.
  static const double touchTargetComfortable = 56.0;
}

/// Shadows.
abstract final class ElevationTokens {
  /// `elevation.level0`.
  static const level0 = ElevationToken(
    color: 0x00000000,
    offsetY: 0.0,
    blur: 0.0,
    spread: 0.0,
  );

  /// `elevation.level1`.
  static const level1 = ElevationToken(
    color: 0x1F000000,
    offsetY: 1.0,
    blur: 3.0,
    spread: 0.0,
  );

  /// `elevation.level2`.
  static const level2 = ElevationToken(
    color: 0x29000000,
    offsetY: 3.0,
    blur: 8.0,
    spread: 0.0,
  );
}
