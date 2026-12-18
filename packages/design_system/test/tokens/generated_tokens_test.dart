import 'dart:convert';
import 'dart:io';

import 'package:design_system/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

TokenSet _read(String name) => TokenSet.fromJson(
  jsonDecode(File('../../design/tokens/$name').readAsStringSync())
      as Map<String, Object?>,
);

void main() {
  test('tokens.g.dart is in sync with design/tokens', () {
    final expected = generateTokensSource(
      light: _read('color.light.json'),
      dark: _read('color.dark.json'),
      typography: _read('typography.json'),
      dimension: _read('dimension.json'),
    );
    expect(
      File('lib/src/generated/tokens.g.dart').readAsStringSync(),
      expected,
      reason:
          'Run `dart run tool/generate_tokens.dart` in packages/design_system.',
    );
  });
}
