import 'dart:io';

import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the variable font and its license are bundled', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: ${AppTheme.fontFamily}'));
    expect(
      pubspec,
      contains('asset: fonts/AtkinsonHyperlegibleNext-Variable.ttf'),
    );
    expect(pubspec, contains('- fonts/OFL.txt'));
    expect(
      File('fonts/AtkinsonHyperlegibleNext-Variable.ttf').lengthSync(),
      greaterThan(100000),
    );
    expect(
      File('fonts/OFL.txt').readAsStringSync(),
      contains('SIL OPEN FONT LICENSE Version 1.1'),
    );
  });

  testWidgets('the font license shows on the licenses page', (tester) async {
    registerDesignSystemLicenses();
    registerDesignSystemLicenses();
    final entries = await tester.runAsync(
      () => LicenseRegistry.licenses
          .where((entry) => entry.packages.contains(AppTheme.fontFamily))
          .toList(),
    );
    expect(entries, hasLength(1));
    final text = entries!.single.paragraphs.map((p) => p.text).join('\n');
    expect(text, contains('SIL OPEN FONT LICENSE'));
  });
}
