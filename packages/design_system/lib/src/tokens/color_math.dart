import 'dart:math' as math;

/// An opaque sRGB color with 8-bit channels.
final class Rgb {
  const Rgb(this.red, this.green, this.blue);

  /// Parses `#RRGGBB` (any letter case).
  factory Rgb.parse(String hex) {
    final match = _hexPattern.firstMatch(hex);
    if (match == null) {
      throw FormatException('Expected a #RRGGBB color', hex);
    }
    final value = int.parse(match.group(1)!, radix: 16);
    return Rgb((value >> 16) & 0xFF, (value >> 8) & 0xFF, value & 0xFF);
  }

  static final _hexPattern = RegExp(r'^#([0-9A-Fa-f]{6})$');

  final int red;
  final int green;
  final int blue;

  /// `#RRGGBB` in upper case.
  String get hex => '#${[
        red,
        green,
        blue
      ].map((c) => c.toRadixString(16).padLeft(2, '0')).join().toUpperCase()}';

  @override
  bool operator ==(Object other) =>
      other is Rgb &&
      other.red == red &&
      other.green == green &&
      other.blue == blue;

  @override
  int get hashCode => Object.hash(red, green, blue);

  @override
  String toString() => 'Rgb($hex)';
}

/// WCAG 2.2 contrast ratio between two opaque colors, from 1 to 21.
double contrastRatio(Rgb a, Rgb b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// Color vision deficiencies simulated by [simulate].
enum ColorVision { protanopia, deuteranopia, tritanopia }

/// How [color] looks with [vision], using the matrices of Machado, Oliveira
/// and Fernandes (2009) at severity 1.0, applied in linear RGB.
Rgb simulate(Rgb color, ColorVision vision) {
  final m = _machado[vision]!;
  final c = _linear(color);
  final out = [
    for (var row = 0; row < 3; row++)
      m[row][0] * c[0] + m[row][1] * c[1] + m[row][2] * c[2],
  ];
  return Rgb(_encode(out[0]), _encode(out[1]), _encode(out[2]));
}

/// CIE76 color difference (Euclidean distance in CIELAB, D65). Around 2 is
/// barely visible; above 20 the colors are clearly different.
double deltaE(Rgb a, Rgb b) {
  final la = _lab(a);
  final lb = _lab(b);
  var sum = 0.0;
  for (var i = 0; i < 3; i++) {
    sum += (la[i] - lb[i]) * (la[i] - lb[i]);
  }
  return math.sqrt(sum);
}

const _machado = {
  ColorVision.protanopia: [
    [0.152286, 1.052583, -0.204868],
    [0.114503, 0.786281, 0.099216],
    [-0.003882, -0.048116, 1.051998],
  ],
  ColorVision.deuteranopia: [
    [0.367322, 0.860646, -0.227968],
    [0.280085, 0.672501, 0.047413],
    [-0.011820, 0.042940, 0.968881],
  ],
  ColorVision.tritanopia: [
    [1.255528, -0.076749, -0.178779],
    [-0.078411, 0.930809, 0.147602],
    [0.004733, 0.691367, 0.303900],
  ],
};

double _channel(int value) {
  final c = value / 255;
  return c <= 0.04045
      ? c / 12.92
      : math.pow((c + 0.055) / 1.055, 2.4) as double;
}

List<double> _linear(Rgb c) => [
      _channel(c.red),
      _channel(c.green),
      _channel(c.blue),
    ];

int _encode(double linear) {
  final c = linear.clamp(0.0, 1.0);
  final srgb =
      c <= 0.0031308 ? c * 12.92 : 1.055 * math.pow(c, 1 / 2.4) - 0.055;
  return (srgb * 255).round().clamp(0, 255);
}

double _relativeLuminance(Rgb c) {
  final l = _linear(c);
  return 0.2126 * l[0] + 0.7152 * l[1] + 0.0722 * l[2];
}

List<double> _lab(Rgb c) {
  final l = _linear(c);
  final x = (0.4124564 * l[0] + 0.3575761 * l[1] + 0.1804375 * l[2]) / 0.95047;
  final y = 0.2126729 * l[0] + 0.7151522 * l[1] + 0.0721750 * l[2];
  final z = (0.0193339 * l[0] + 0.1191920 * l[1] + 0.9503041 * l[2]) / 1.08883;
  double f(double t) => t > 216 / 24389
      ? math.pow(t, 1 / 3) as double
      : (24389 / 27 * t + 16) / 116;
  final fx = f(x);
  final fy = f(y);
  final fz = f(z);
  return [116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)];
}
