import 'dart:convert';
import 'dart:io';

import 'package:design_system/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

/// Checks the versioned tokens in `design/tokens/`, the source of truth of the
/// design system (the Figma file mirrors them).
void main() {
  final root = Directory('../../design/tokens');
  Map<String, Object?> read(String name) =>
      jsonDecode(File('${root.path}/$name').readAsStringSync())
          as Map<String, Object?>;

  final themes = {
    'light': TokenSet.fromJson(read('color.light.json')),
    'dark': TokenSet.fromJson(read('color.dark.json')),
  };
  final typography = TokenSet.fromJson(read('typography.json'));
  final dimension = TokenSet.fromJson(read('dimension.json'));
  final spec = ContrastSpec.fromJson(read('contrast.json'));

  test('every token file is valid and every alias resolves', () {
    for (final set in [...themes.values, typography, dimension]) {
      expect(set.tokens, isNotEmpty);
      for (final token in set.tokens.values) {
        expect(TokenSet.knownTypes, contains(token.type), reason: token.path);
      }
    }
    expect(
      typography.resolve('typography.body').value,
      containsPair('fontFamily', 'Atkinson Hyperlegible Next'),
    );
  });

  test('color components agree with the hex value', () {
    for (final set in themes.values) {
      for (final token in set.ofType('color')) {
        final value = token.value as Map<String, Object?>;
        final hex = Rgb.parse(value['hex']! as String);
        final components = (value['components']! as List).cast<num>();
        expect(value['colorSpace'], 'srgb', reason: token.path);
        expect(components[0] * 255, closeTo(hex.red, 0.5), reason: token.path);
        expect(
          components[1] * 255,
          closeTo(hex.green, 0.5),
          reason: token.path,
        );
        expect(components[2] * 255, closeTo(hex.blue, 0.5), reason: token.path);
      }
    }
  });

  test('light and dark themes define the same colors', () {
    expect(
      themes['dark']!.tokens.keys.toSet(),
      themes['light']!.tokens.keys.toSet(),
    );
  });

  test('every color is checked in a pair or declared decorative', () {
    final names = themes['light']!
        .ofType('color')
        .map((t) => t.path.substring('color.'.length))
        .toSet();
    final checked = {
      for (final pair in spec.pairs) ...[pair.foreground, pair.background],
      ...spec.decorative,
    };
    expect(checked.difference(names), isEmpty, reason: 'unknown colors');
    expect(names.difference(checked), isEmpty, reason: 'unchecked colors');
  });

  for (final MapEntry(key: mode, value: set) in themes.entries) {
    final report = ContrastReport(spec, set);

    test('$mode: every pair reaches its WCAG minimum', () {
      for (final row in report.pairs) {
        expect(
          row.ratio,
          greaterThanOrEqualTo(row.minimum),
          reason: '${row.pair.foreground} on ${row.pair.background}',
        );
      }
    });

    test('$mode: every pair keeps its minimum with color blindness', () {
      for (final row in report.pairs) {
        expect(
          row.worstSimulatedRatio,
          greaterThanOrEqualTo(row.minimum),
          reason: '${row.pair.foreground} on ${row.pair.background}',
        );
      }
    });

    test('$mode: right and "not yet" stay distinct with color blindness', () {
      for (final row in report.distinct) {
        expect(
          row.worstDeltaE,
          greaterThanOrEqualTo(spec.distinctMinimumDeltaE),
          reason: '${row.a} vs ${row.b}',
        );
      }
    });
  }

  test('touch targets are at least 48 dp', () {
    final min = dimension.px('size.touchTarget');
    expect(min, greaterThanOrEqualTo(48));
    expect(
      dimension.px('size.touchTargetComfortable'),
      greaterThanOrEqualTo(min),
    );
  });

  test('type scale: readable sizes and line heights for text at 200%', () {
    final styles = typography.ofType('typography').toList();
    expect(styles, isNotEmpty);
    for (final style in styles) {
      final value =
          typography.resolve(style.path).value as Map<String, Object?>;
      final size = (value['fontSize']! as Map)['value'] as num;
      final lineHeight = value['lineHeight']! as num;
      expect(size, greaterThanOrEqualTo(14), reason: style.path);
      expect(lineHeight, greaterThanOrEqualTo(1.2), reason: style.path);
    }
    for (final reading in ['bodyLarge', 'body', 'caption']) {
      final value =
          typography.resolve('typography.$reading').value
              as Map<String, Object?>;
      expect(value['lineHeight'], greaterThanOrEqualTo(1.5), reason: reading);
    }
  });

  test('the contrast table in docs/design-system.md is up to date', () {
    final doc = File('../../docs/design-system.md').readAsStringSync();
    final table = contrastMarkdown(
      spec,
      light: themes['light']!,
      dark: themes['dark']!,
    );
    const start = '<!-- contrast-table:start -->';
    const end = '<!-- contrast-table:end -->';
    final from = doc.indexOf(start);
    final to = doc.indexOf(end);
    expect(from, isNot(-1), reason: 'missing $start');
    // Normalize line endings to LF for cross-platform comparison.
    final docTable = doc
        .substring(from + start.length, to)
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();
    final expectedTable = table
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();
    expect(
      docTable,
      expectedTable,
      reason:
          'Run `dart run tool/contrast_report.dart` in packages/design_system '
          'and paste the output between the markers.',
    );
  });
}
