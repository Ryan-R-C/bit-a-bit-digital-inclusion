import 'color_math.dart';
import 'token_set.dart';

/// A foreground/background pair from `design/tokens/contrast.json`.
final class ContrastPair {
  const ContrastPair(this.foreground, this.background, this.kind, this.use);

  final String foreground;
  final String background;

  /// `text` (4.5:1) or `ui` (3:1).
  final String kind;

  /// Where the pair appears, in Portuguese (it goes to the docs).
  final String use;
}

/// Two colors that must look different, also with color blindness.
final class DistinctPair {
  const DistinctPair(this.a, this.b, this.use);

  final String a;
  final String b;
  final String use;
}

/// The contents of `design/tokens/contrast.json`.
final class ContrastSpec {
  const ContrastSpec({
    required this.minimum,
    required this.pairs,
    required this.decorative,
    required this.distinct,
    required this.distinctMinimumDeltaE,
  });

  factory ContrastSpec.fromJson(Map<String, Object?> json) => ContrastSpec(
        minimum: {
          for (final MapEntry(:key, :value)
              in (json['minimum']! as Map<String, Object?>).entries)
            key: (value! as num).toDouble(),
        },
        pairs: [
          for (final p in (json['pairs']! as List).cast<Map<String, Object?>>())
            ContrastPair(
              p['foreground']! as String,
              p['background']! as String,
              p['kind']! as String,
              p['use']! as String,
            ),
        ],
        decorative: (json['decorative']! as Map<String, Object?>).keys.toSet(),
        distinct: [
          for (final p
              in (json['distinct']! as List).cast<Map<String, Object?>>())
            DistinctPair(
                p['a']! as String, p['b']! as String, p['use']! as String),
        ],
        distinctMinimumDeltaE:
            (json['distinctMinimumDeltaE']! as num).toDouble(),
      );

  final Map<String, double> minimum;
  final List<ContrastPair> pairs;
  final Set<String> decorative;
  final List<DistinctPair> distinct;
  final double distinctMinimumDeltaE;
}

/// Contrast of one pair in one theme.
final class PairResult {
  const PairResult(this.pair, this.minimum, this.ratio, this.simulatedRatios);

  final ContrastPair pair;
  final double minimum;
  final double ratio;
  final Map<ColorVision, double> simulatedRatios;

  double get worstSimulatedRatio =>
      simulatedRatios.values.reduce((a, b) => a < b ? a : b);
}

/// Color difference of one distinct pair in one theme.
final class DistinctResult {
  const DistinctResult(this.a, this.b, this.use, this.normal, this.simulated);

  final String a;
  final String b;
  final String use;
  final double normal;
  final Map<ColorVision, double> simulated;

  double get worstDeltaE =>
      [normal, ...simulated.values].reduce((x, y) => x < y ? x : y);
}

/// Every check of [ContrastSpec] computed for one color theme.
final class ContrastReport {
  ContrastReport(ContrastSpec spec, TokenSet colors)
      : pairs = [
          for (final pair in spec.pairs)
            _pair(pair, spec.minimum[pair.kind]!, colors),
        ],
        distinct = [for (final d in spec.distinct) _distinct(d, colors)];

  final List<PairResult> pairs;
  final List<DistinctResult> distinct;

  static Rgb _color(TokenSet colors, String name) {
    final value = colors.resolve('color.$name').value! as Map<String, Object?>;
    return Rgb.parse(value['hex']! as String);
  }

  static PairResult _pair(ContrastPair pair, double minimum, TokenSet colors) {
    final fg = _color(colors, pair.foreground);
    final bg = _color(colors, pair.background);
    return PairResult(pair, minimum, contrastRatio(fg, bg), {
      for (final vision in ColorVision.values)
        vision: contrastRatio(simulate(fg, vision), simulate(bg, vision)),
    });
  }

  static DistinctResult _distinct(DistinctPair d, TokenSet colors) {
    final a = _color(colors, d.a);
    final b = _color(colors, d.b);
    return DistinctResult(d.a, d.b, d.use, deltaE(a, b), {
      for (final vision in ColorVision.values)
        vision: deltaE(simulate(a, vision), simulate(b, vision)),
    });
  }
}

/// The contrast tables of `docs/design-system.md`, in Portuguese.
String contrastMarkdown(
  ContrastSpec spec, {
  required TokenSet light,
  required TokenSet dark,
}) {
  final l = ContrastReport(spec, light);
  final d = ContrastReport(spec, dark);
  String ratio(double r) => '${_decimal(r)}:1';
  final out = StringBuffer()
    ..writeln(
      '| Texto ou elemento | Fundo | Uso | Mínimo | Claro | Escuro '
      '| Pior caso com daltonismo (claro / escuro) |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (var i = 0; i < l.pairs.length; i++) {
    final a = l.pairs[i];
    final b = d.pairs[i];
    out.writeln(
      '| `${a.pair.foreground}` | `${a.pair.background}` | ${a.pair.use} '
      '| ${ratio(a.minimum)} | ${ratio(a.ratio)} | ${ratio(b.ratio)} '
      '| ${ratio(a.worstSimulatedRatio)} / ${ratio(b.worstSimulatedRatio)} |',
    );
  }
  out
    ..writeln()
    ..writeln(
      'Diferença de cor (ΔE CIE76) entre "Certo" e "Ainda não"; mínimo '
      '${_decimal(spec.distinctMinimumDeltaE, 0)}:',
    )
    ..writeln()
    ..writeln(
      '| Par | Uso | Tema | Visão típica | Protanopia | Deuteranopia '
      '| Tritanopia |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final (name, report) in [('claro', l), ('escuro', d)]) {
    for (final r in report.distinct) {
      String e(double v) => _decimal(v, 0);
      out.writeln(
        '| `${r.a}` × `${r.b}` | ${r.use} | $name | ${e(r.normal)} '
        '| ${e(r.simulated[ColorVision.protanopia]!)} '
        '| ${e(r.simulated[ColorVision.deuteranopia]!)} '
        '| ${e(r.simulated[ColorVision.tritanopia]!)} |',
      );
    }
  }
  return out.toString();
}

String _decimal(double value, [int digits = 2]) =>
    value.toStringAsFixed(digits).replaceAll('.', ',');
