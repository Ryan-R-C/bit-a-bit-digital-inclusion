import 'dart:math' as math;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

double _contrastRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

  test('light and dark themes have the matching brightness', () {
    expect(themes['light']!.colorScheme.brightness, Brightness.light);
    expect(themes['dark']!.colorScheme.brightness, Brightness.dark);
  });

  for (final MapEntry(key: name, value: theme) in themes.entries) {
    test('$name theme: text on surface reaches WCAG AA contrast (4.5:1)', () {
      final scheme = theme.colorScheme;

      expect(
        _contrastRatio(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
    });

    test('$name theme: minimum touch target is 48 dp', () {
      expect(theme.materialTapTargetSize, MaterialTapTargetSize.padded);
    });
  }
}
