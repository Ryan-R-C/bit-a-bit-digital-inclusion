import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

/// Flutter's accessibility guidelines on every component, in both themes,
/// with the text at 200% in both themes, and at 200% on a 320 dp wide
/// entry-level phone.
void main() {
  const variants = {
    'light': (dark: false, scale: 1.0, width: 400.0),
    'dark': (dark: true, scale: 1.0, width: 400.0),
    'light 200%': (dark: false, scale: 2.0, width: 400.0),
    'dark 200%': (dark: true, scale: 2.0, width: 400.0),
    'light 200% 320 dp': (dark: false, scale: 2.0, width: 320.0),
  };

  for (final section in catalogSections) {
    for (final MapEntry(key: name, value: variant) in variants.entries) {
      testWidgets('${section.id} meets the guidelines ($name)', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpComponent(
          tester,
          Builder(builder: section.builder),
          dark: variant.dark,
          textScale: variant.scale,
          width: variant.width,
        );
        expect(tester.takeException(), isNull, reason: 'layout overflow');
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        semantics.dispose();
      });
    }
  }
}
