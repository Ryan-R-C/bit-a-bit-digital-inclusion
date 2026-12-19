import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final themes = {
    'light': (AppTheme.light(), _light, AppColors.light),
    'dark': (AppTheme.dark(), _dark, AppColors.dark),
  };

  for (final MapEntry(key: name, value: (theme, tokens, colors))
      in themes.entries) {
    group('$name theme', () {
      test('ColorScheme comes from the color tokens', () {
        final scheme = theme.colorScheme;
        final actual = {
          'primary': scheme.primary,
          'onPrimary': scheme.onPrimary,
          'primaryContainer': scheme.primaryContainer,
          'onPrimaryContainer': scheme.onPrimaryContainer,
          'error': scheme.error,
          'onError': scheme.onError,
          'errorContainer': scheme.errorContainer,
          'onErrorContainer': scheme.onErrorContainer,
          'surface': scheme.surface,
          'onSurface': scheme.onSurface,
          'onSurfaceVariant': scheme.onSurfaceVariant,
          'surfaceContainer': scheme.surfaceContainer,
          'surfaceContainerHigh': scheme.surfaceContainerHigh,
          'outline': scheme.outline,
          'outlineVariant': scheme.outlineVariant,
          'reward': scheme.secondary,
          'success': scheme.tertiary,
        };
        for (final MapEntry(:key, :value) in actual.entries) {
          expect(value.toARGB32(), tokens[key], reason: key);
        }
      });

      test('AppColors extension comes from the tokens', () {
        final extension = theme.extension<AppColors>()!;
        expect(extension, same(colors));
        expect(extension.focus.toARGB32(), tokens['focus']);
        expect(extension.success.toARGB32(), tokens['success']);
        expect(extension.notYet.toARGB32(), tokens['error']);
        expect(extension.notYetContainer.toARGB32(), tokens['errorContainer']);
        expect(extension.reward.toARGB32(), tokens['reward']);
      });

      test('text styles use the bundled font and the typography tokens', () {
        final text = theme.textTheme;
        final styles = {
          text.displayLarge: TypographyTokens.display,
          text.headlineLarge: TypographyTokens.headline,
          text.titleLarge: TypographyTokens.title,
          text.titleMedium: TypographyTokens.titleSmall,
          text.bodyLarge: TypographyTokens.bodyLarge,
          text.bodyMedium: TypographyTokens.body,
          text.labelLarge: TypographyTokens.label,
          text.bodySmall: TypographyTokens.caption,
        };
        for (final MapEntry(key: style, value: token) in styles.entries) {
          expect(
            style!.fontFamily,
            'packages/design_system/Atkinson Hyperlegible Next',
          );
          expect(style.fontSize, token.fontSize);
          expect(style.height, token.lineHeight);
          expect(style.fontWeight!.value, token.fontWeight);
          expect(style.fontVariations, [
            FontVariation.weight(token.fontWeight.toDouble()),
          ]);
          expect(style.color, theme.colorScheme.onSurface);
        }
      });

      test('tap targets are padded to 48 dp', () {
        expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
        expect(SizeTokens.touchTarget, 48);
      });
    });
  }

  test('a weight between hundreds keeps the exact wght axis', () {
    const token = TextStyleToken(
      fontSize: 16,
      fontWeight: 450,
      letterSpacing: 0,
      lineHeight: 1.5,
    );
    final style = AppTheme.textStyle(token);
    expect(style.fontWeight, FontWeight.w400);
    expect(style.fontVariations, [const FontVariation.weight(450)]);
  });

  test('AppColors.lerp and copyWith', () {
    final mid = AppColors.light.lerp(AppColors.dark, 1);
    expect(mid.focus, AppColors.dark.focus);
    expect(AppColors.light.lerp(null, 0.5), same(AppColors.light));
    final copy = AppColors.light.copyWith(focus: const Color(0xFF000000));
    expect(copy.focus, const Color(0xFF000000));
    expect(copy.success, AppColors.light.success);
  });
}

const _light = {
  'primary': LightColors.primary,
  'onPrimary': LightColors.onPrimary,
  'primaryContainer': LightColors.primaryContainer,
  'onPrimaryContainer': LightColors.onPrimaryContainer,
  'error': LightColors.error,
  'onError': LightColors.onError,
  'errorContainer': LightColors.errorContainer,
  'onErrorContainer': LightColors.onErrorContainer,
  'surface': LightColors.surface,
  'onSurface': LightColors.onSurface,
  'onSurfaceVariant': LightColors.onSurfaceVariant,
  'surfaceContainer': LightColors.surfaceContainer,
  'surfaceContainerHigh': LightColors.surfaceContainerHigh,
  'outline': LightColors.outline,
  'outlineVariant': LightColors.outlineVariant,
  'reward': LightColors.reward,
  'success': LightColors.success,
  'focus': LightColors.focus,
};

const _dark = {
  'primary': DarkColors.primary,
  'onPrimary': DarkColors.onPrimary,
  'primaryContainer': DarkColors.primaryContainer,
  'onPrimaryContainer': DarkColors.onPrimaryContainer,
  'error': DarkColors.error,
  'onError': DarkColors.onError,
  'errorContainer': DarkColors.errorContainer,
  'onErrorContainer': DarkColors.onErrorContainer,
  'surface': DarkColors.surface,
  'onSurface': DarkColors.onSurface,
  'onSurfaceVariant': DarkColors.onSurfaceVariant,
  'surfaceContainer': DarkColors.surfaceContainer,
  'surfaceContainerHigh': DarkColors.surfaceContainerHigh,
  'outline': DarkColors.outline,
  'outlineVariant': DarkColors.outlineVariant,
  'reward': DarkColors.reward,
  'success': DarkColors.success,
  'focus': DarkColors.focus,
};
