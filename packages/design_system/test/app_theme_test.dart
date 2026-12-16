import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) =>
    a.computeLuminance() > b.computeLuminance()
    ? (a.computeLuminance() + 0.05) / (b.computeLuminance() + 0.05)
    : (b.computeLuminance() + 0.05) / (a.computeLuminance() + 0.05);

void main() {
  group('AppTheme', () {
    test('light and dark themes have the matching brightness', () {
      expect(AppTheme.light().brightness, Brightness.light);
      expect(AppTheme.dark().brightness, Brightness.dark);
    });

    test('light theme uses tokens for ColorScheme', () {
      final cs = AppTheme.light().colorScheme;

      expect(cs.primary.toARGB32(), LightColors.primary);
      expect(cs.onPrimary.toARGB32(), LightColors.onPrimary);
      expect(cs.primaryContainer.toARGB32(), LightColors.primaryContainer);
      expect(cs.onPrimaryContainer.toARGB32(), LightColors.onPrimaryContainer);

      expect(cs.secondary.toARGB32(), LightColors.reward);
      expect(cs.onSecondary.toARGB32(), LightColors.onReward);
      expect(cs.secondaryContainer.toARGB32(), LightColors.rewardContainer);
      expect(cs.onSecondaryContainer.toARGB32(), LightColors.onRewardContainer);

      expect(cs.tertiary.toARGB32(), LightColors.success);
      expect(cs.onTertiary.toARGB32(), LightColors.onSuccess);
      expect(cs.tertiaryContainer.toARGB32(), LightColors.successContainer);
      expect(cs.onTertiaryContainer.toARGB32(), LightColors.onSuccessContainer);

      expect(cs.error.toARGB32(), LightColors.error);
      expect(cs.onError.toARGB32(), LightColors.onError);
      expect(cs.errorContainer.toARGB32(), LightColors.errorContainer);
      expect(cs.onErrorContainer.toARGB32(), LightColors.onErrorContainer);

      expect(cs.surface.toARGB32(), LightColors.surface);
      expect(cs.onSurface.toARGB32(), LightColors.onSurface);
      expect(cs.surfaceContainer.toARGB32(), LightColors.surfaceContainer);
      expect(
        cs.surfaceContainerHigh.toARGB32(),
        LightColors.surfaceContainerHigh,
      );

      expect(cs.outline.toARGB32(), LightColors.outline);
      expect(cs.outlineVariant.toARGB32(), LightColors.outlineVariant);
    });

    test('dark theme uses tokens for ColorScheme', () {
      final cs = AppTheme.dark().colorScheme;

      expect(cs.primary.toARGB32(), DarkColors.primary);
      expect(cs.onPrimary.toARGB32(), DarkColors.onPrimary);
      expect(cs.primaryContainer.toARGB32(), DarkColors.primaryContainer);
      expect(cs.onPrimaryContainer.toARGB32(), DarkColors.onPrimaryContainer);

      expect(cs.secondary.toARGB32(), DarkColors.reward);
      expect(cs.onSecondary.toARGB32(), DarkColors.onReward);
      expect(cs.secondaryContainer.toARGB32(), DarkColors.rewardContainer);
      expect(cs.onSecondaryContainer.toARGB32(), DarkColors.onRewardContainer);

      expect(cs.tertiary.toARGB32(), DarkColors.success);
      expect(cs.onTertiary.toARGB32(), DarkColors.onSuccess);
      expect(cs.tertiaryContainer.toARGB32(), DarkColors.successContainer);
      expect(cs.onTertiaryContainer.toARGB32(), DarkColors.onSuccessContainer);

      expect(cs.error.toARGB32(), DarkColors.error);
      expect(cs.onError.toARGB32(), DarkColors.onError);
      expect(cs.errorContainer.toARGB32(), DarkColors.errorContainer);
      expect(cs.onErrorContainer.toARGB32(), DarkColors.onErrorContainer);

      expect(cs.surface.toARGB32(), DarkColors.surface);
      expect(cs.onSurface.toARGB32(), DarkColors.onSurface);
      expect(cs.surfaceContainer.toARGB32(), DarkColors.surfaceContainer);
      expect(
        cs.surfaceContainerHigh.toARGB32(),
        DarkColors.surfaceContainerHigh,
      );

      expect(cs.outline.toARGB32(), DarkColors.outline);
      expect(cs.outlineVariant.toARGB32(), DarkColors.outlineVariant);
    });

    test('materialTapTargetSize is padded in both themes', () {
      expect(
        AppTheme.light().materialTapTargetSize,
        MaterialTapTargetSize.padded,
      );
      expect(
        AppTheme.dark().materialTapTargetSize,
        MaterialTapTargetSize.padded,
      );
    });

    test('AppColors extension available in both themes', () {
      expect(
        AppTheme.light().extension<AppColors>()!.focus.toARGB32(),
        LightColors.focus,
      );
      expect(
        AppTheme.dark().extension<AppColors>()!.focus.toARGB32(),
        DarkColors.focus,
      );
    });

    test('TextTheme uses typography tokens in light theme', () {
      final tt = AppTheme.light().textTheme;

      expect(tt.displayLarge?.fontSize, TypographyTokens.display.fontSize);
      expect(
        tt.displayLarge?.fontWeight?.value,
        TypographyTokens.display.fontWeight,
      );

      expect(tt.headlineLarge?.fontSize, TypographyTokens.headline.fontSize);
      expect(tt.titleLarge?.fontSize, TypographyTokens.title.fontSize);
      expect(tt.titleMedium?.fontSize, TypographyTokens.titleSmall.fontSize);
      expect(tt.bodyLarge?.fontSize, TypographyTokens.bodyLarge.fontSize);
      expect(tt.bodyMedium?.fontSize, TypographyTokens.body.fontSize);
      expect(tt.labelLarge?.fontSize, TypographyTokens.label.fontSize);
      expect(tt.bodySmall?.fontSize, TypographyTokens.caption.fontSize);
    });

    test('TextTheme uses typography tokens in dark theme', () {
      final tt = AppTheme.dark().textTheme;

      expect(tt.displayLarge?.fontSize, TypographyTokens.display.fontSize);
      expect(tt.headlineLarge?.fontSize, TypographyTokens.headline.fontSize);
      expect(tt.titleLarge?.fontSize, TypographyTokens.title.fontSize);
      expect(tt.titleMedium?.fontSize, TypographyTokens.titleSmall.fontSize);
      expect(tt.bodyLarge?.fontSize, TypographyTokens.bodyLarge.fontSize);
      expect(tt.bodyMedium?.fontSize, TypographyTokens.body.fontSize);
      expect(tt.labelLarge?.fontSize, TypographyTokens.label.fontSize);
      expect(tt.bodySmall?.fontSize, TypographyTokens.caption.fontSize);
    });
  });

  group('accessibility', () {
    test('light theme: text on surface reaches WCAG AA contrast (4.5:1)', () {
      final cs = AppTheme.light().colorScheme;
      expect(_contrast(cs.onSurface, cs.surface), greaterThanOrEqualTo(4.5));
    });

    test('light theme: minimum touch target is 48 dp', () {
      final theme = AppTheme.light();
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    });

    test('dark theme: text on surface reaches WCAG AA contrast (4.5:1)', () {
      final cs = AppTheme.dark().colorScheme;
      expect(_contrast(cs.onSurface, cs.surface), greaterThanOrEqualTo(4.5));
    });

    test('dark theme: minimum touch target is 48 dp', () {
      final theme = AppTheme.dark();
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    });
  });
}
