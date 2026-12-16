import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Atkinson Hyperlegible Next font', () {
    test('TextTheme styles use Atkinson fontFamily', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      for (final style in <TextStyle?>[
        light.textTheme.displayLarge,
        light.textTheme.headlineLarge,
        light.textTheme.titleLarge,
        light.textTheme.titleMedium,
        light.textTheme.bodyLarge,
        light.textTheme.bodyMedium,
        light.textTheme.labelLarge,
        light.textTheme.bodySmall,
      ]) {
        expect(style?.fontFamily, 'AtkinsonHyperlegibleNext');
      }

      for (final style in <TextStyle?>[
        dark.textTheme.displayLarge,
        dark.textTheme.headlineLarge,
        dark.textTheme.titleLarge,
        dark.textTheme.titleMedium,
        dark.textTheme.bodyLarge,
        dark.textTheme.bodyMedium,
        dark.textTheme.labelLarge,
        dark.textTheme.bodySmall,
      ]) {
        expect(style?.fontFamily, 'AtkinsonHyperlegibleNext');
      }
    });

    test('TextTheme styles use fontVariations for wght axis', () {
      final light = AppTheme.light();
      final dark = AppTheme.dark();

      for (final style in <TextStyle?>[
        light.textTheme.displayLarge,
        light.textTheme.headlineLarge,
        light.textTheme.titleLarge,
        light.textTheme.titleMedium,
        light.textTheme.bodyLarge,
        light.textTheme.bodyMedium,
        light.textTheme.labelLarge,
        light.textTheme.bodySmall,
      ]) {
        final variations = style?.fontVariations?.toList() ?? [];
        expect(
          variations.any((v) => v.axis == 'wght'),
          isTrue,
          reason: 'style should have wght fontVariation',
        );
      }

      for (final style in <TextStyle?>[
        dark.textTheme.displayLarge,
        dark.textTheme.headlineLarge,
        dark.textTheme.titleLarge,
        dark.textTheme.titleMedium,
        dark.textTheme.bodyLarge,
        dark.textTheme.bodyMedium,
        dark.textTheme.labelLarge,
        dark.textTheme.bodySmall,
      ]) {
        final variations = style?.fontVariations?.toList() ?? [];
        expect(
          variations.any((v) => v.axis == 'wght'),
          isTrue,
          reason: 'style should have wght fontVariation',
        );
      }
    });
  });

  group('OFL license', () {
    test('registerAtkinsonLicense is a function', () {
      expect(registerAtkinsonLicense, isA<Future<void> Function()>());
    });
  });
}
