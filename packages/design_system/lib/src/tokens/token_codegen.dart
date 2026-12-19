import 'token_set.dart';

/// Builds the source of `lib/src/generated/tokens.g.dart` from the DTCG
/// token sets in `design/tokens/`.
///
/// Pure Dart and deterministic: keys are sorted and the output is already in
/// `dart format` style, so a test can compare it byte for byte with the
/// committed file.
String generateTokensSource({
  required TokenSet light,
  required TokenSet dark,
  required TokenSet typography,
  required TokenSet dimension,
}) {
  final out = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND.')
    ..writeln('// Source: design/tokens/*.json (DTCG).')
    ..writeln('// Run `dart run tool/generate_tokens.dart` in')
    ..writeln('// packages/design_system to update it.')
    ..writeln()
    ..writeln('/// A text style token: size, weight, letter spacing and line')
    ..writeln('/// height.')
    ..writeln('final class TextStyleToken {')
    ..writeln('  /// Creates a [TextStyleToken].')
    ..writeln('  const TextStyleToken({')
    ..writeln('    required this.fontSize,')
    ..writeln('    required this.fontWeight,')
    ..writeln('    required this.letterSpacing,')
    ..writeln('    required this.lineHeight,')
    ..writeln('  });')
    ..writeln()
    ..writeln('  /// Font size in logical pixels.')
    ..writeln('  final double fontSize;')
    ..writeln()
    ..writeln('  /// Weight on the `wght` axis (100 to 900).')
    ..writeln('  final int fontWeight;')
    ..writeln()
    ..writeln('  /// Letter spacing in logical pixels.')
    ..writeln('  final double letterSpacing;')
    ..writeln()
    ..writeln('  /// Line height as a multiple of [fontSize].')
    ..writeln('  final double lineHeight;')
    ..writeln('}')
    ..writeln()
    ..writeln('/// A shadow token.')
    ..writeln('final class ElevationToken {')
    ..writeln('  /// Creates an [ElevationToken].')
    ..writeln('  const ElevationToken({')
    ..writeln('    required this.color,')
    ..writeln('    required this.offsetY,')
    ..writeln('    required this.blur,')
    ..writeln('    required this.spread,')
    ..writeln('  });')
    ..writeln()
    ..writeln('  /// Shadow color as ARGB.')
    ..writeln('  final int color;')
    ..writeln()
    ..writeln('  /// Vertical offset in logical pixels.')
    ..writeln('  final double offsetY;')
    ..writeln()
    ..writeln('  /// Blur radius in logical pixels.')
    ..writeln('  final double blur;')
    ..writeln()
    ..writeln('  /// Spread in logical pixels.')
    ..writeln('  final double spread;')
    ..writeln('}');

  _colors(out, 'LightColors', 'Colors of the light theme, as ARGB.', light);
  _colors(out, 'DarkColors', 'Colors of the dark theme, as ARGB.', dark);

  _open(out, 'TypographyTokens', 'Text styles (Atkinson Hyperlegible Next).');
  for (final path in _paths(typography, 'typography')) {
    final value = typography.resolve(path).value! as Map<String, Object?>;
    final size = (value['fontSize']! as Map<String, Object?>)['value']! as num;
    final spacing =
        (value['letterSpacing']! as Map<String, Object?>)['value']! as num;
    out
      ..writeln()
      ..writeln('  /// `$path`.')
      ..writeln('  static const ${_name(path)} = TextStyleToken(')
      ..writeln('    fontSize: ${_double(size)},')
      ..writeln('    fontWeight: ${value['fontWeight']},')
      ..writeln('    letterSpacing: ${_double(spacing)},')
      ..writeln('    lineHeight: ${_double(value['lineHeight']! as num)},')
      ..writeln('  );');
  }
  out.writeln('}');

  _dimensions(out, 'SpaceTokens', 'Spacing, in logical pixels.', dimension, [
    'space',
  ]);
  _dimensions(
    out,
    'RadiusTokens',
    'Corner radii, in logical pixels.',
    dimension,
    ['radius'],
  );
  _dimensions(
    out,
    'BorderWidthTokens',
    'Border widths, in logical pixels.',
    dimension,
    ['borderWidth'],
  );
  _dimensions(
    out,
    'SizeTokens',
    'Sizes (touch targets, icons, cards, widths), in logical pixels.',
    dimension,
    ['size'],
  );

  _open(out, 'ElevationTokens', 'Shadows.');
  for (final path in _paths(dimension, 'elevation')) {
    final value = dimension.resolve(path).value! as Map<String, Object?>;
    final color = value['color']! as Map<String, Object?>;
    num px(String key) =>
        (value[key]! as Map<String, Object?>)['value']! as num;
    final argb = _argb(
      color['hex']! as String,
      (color['alpha'] as num?)?.toDouble(),
    );
    out
      ..writeln()
      ..writeln('  /// `$path`.')
      ..writeln('  static const ${_name(path)} = ElevationToken(')
      ..writeln('    color: $argb,')
      ..writeln('    offsetY: ${_double(px('offsetY'))},')
      ..writeln('    blur: ${_double(px('blur'))},')
      ..writeln('    spread: ${_double(px('spread'))},')
      ..writeln('  );');
  }
  out.writeln('}');
  // dart format drops a blank line right after an opening brace.
  return out.toString().replaceAll('{\n\n', '{\n');
}

void _open(StringBuffer out, String name, String doc) => out
  ..writeln()
  ..writeln('/// $doc')
  ..writeln('abstract final class $name {');

void _colors(StringBuffer out, String name, String doc, TokenSet set) {
  _open(out, name, doc);
  for (final path in _paths(set, 'color')) {
    final hex =
        (set.resolve(path).value! as Map<String, Object?>)['hex']! as String;
    out
      ..writeln()
      ..writeln('  /// `$path` ($hex).')
      ..writeln('  static const ${_name(path)} = ${_argb(hex, null)};');
  }
  out.writeln('}');
}

void _dimensions(
  StringBuffer out,
  String name,
  String doc,
  TokenSet set,
  List<String> groups,
) {
  _open(out, name, doc);
  for (final group in groups) {
    for (final path in _paths(set, group)) {
      final description = set.tokens[path]!.description;
      out
        ..writeln()
        ..writeln(
          '  /// `$path`${description == null ? '.' : ': $description'}',
        )
        ..writeln(
          '  static const double ${_name(path)} = ${_double(set.px(path))};',
        );
    }
  }
  out.writeln('}');
}

List<String> _paths(TokenSet set, String group) =>
    set.tokens.keys.where((path) => path.startsWith('$group.')).toList()
      ..sort();

/// Last segment of [path]; `default` is reserved in Dart.
String _name(String path) {
  final name = path.split('.').last;
  return name == 'default' ? 'standard' : name;
}

String _double(num value) => value.toDouble().toString();

String _argb(String hex, double? alpha) {
  final rgb = hex.substring(1).toUpperCase();
  final a = ((alpha ?? 1) * 255).round().toRadixString(16).toUpperCase();
  return '0x${a.padLeft(2, '0')}$rgb';
}
