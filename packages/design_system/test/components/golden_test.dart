@Tags(['golden'])
library;

import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// One golden per component, in the light and dark themes and with the
/// text at 200%. Update with `flutter test --update-goldens`.
void main() {
  const variants = {
    'light': (dark: false, scale: 1.0),
    'dark': (dark: true, scale: 1.0),
    'light_200': (dark: false, scale: 2.0),
  };

  for (final section in catalogSections) {
    for (final MapEntry(key: name, value: variant) in variants.entries) {
      testWidgets('${section.id} $name', (tester) async {
        await pumpComponent(
          tester,
          RepaintBoundary(
            key: const ValueKey('golden'),
            child: ColoredBox(
              color: (variant.dark ? AppTheme.dark() : AppTheme.light())
                  .colorScheme
                  .surface,
              child: Padding(
                padding: const EdgeInsets.all(SpaceTokens.md),
                child: Builder(builder: section.builder),
              ),
            ),
          ),
          dark: variant.dark,
          textScale: variant.scale,
        );
        expect(tester.takeException(), isNull, reason: 'layout overflow');
        await expectLater(
          find.byKey(const ValueKey('golden')),
          matchesGoldenFile('goldens/${section.id}_$name.png'),
        );
      });
    }
  }
}
