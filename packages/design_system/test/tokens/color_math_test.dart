import 'package:design_system/tokens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Rgb.parse', () {
    test('reads #RRGGBB in any case', () {
      expect(Rgb.parse('#1b5e8C'), const Rgb(0x1B, 0x5E, 0x8C));
      expect(Rgb.parse('#1B5E8C').hex, '#1B5E8C');
    });

    test('rejects other formats', () {
      expect(() => Rgb.parse('1B5E8C'), throwsFormatException);
      expect(() => Rgb.parse('#FFF'), throwsFormatException);
      expect(() => Rgb.parse('#GG0000'), throwsFormatException);
    });
  });

  group('contrastRatio (WCAG 2.2)', () {
    test('black on white is 21:1 and the order does not matter', () {
      const black = Rgb(0, 0, 0);
      const white = Rgb(255, 255, 255);
      expect(contrastRatio(black, white), closeTo(21, 1e-9));
      expect(contrastRatio(white, black), closeTo(21, 1e-9));
    });

    test('same color is 1:1', () {
      expect(contrastRatio(Rgb.parse('#777777'), Rgb.parse('#777777')), 1);
    });

    test('matches the published value for #767676 on white (4.54:1)', () {
      final ratio = contrastRatio(Rgb.parse('#767676'), Rgb.parse('#FFFFFF'));
      expect(ratio, closeTo(4.54, 0.01));
    });
  });

  group('simulate (Machado et al. 2009, severity 1.0)', () {
    test('keeps black, white and grays unchanged', () {
      for (final vision in ColorVision.values) {
        for (final gray in ['#000000', '#FFFFFF', '#808080']) {
          final color = Rgb.parse(gray);
          final simulated = simulate(color, vision);
          expect(deltaE(color, simulated), lessThan(1), reason: '$vision');
        }
      }
    });

    test('pure red and green look alike to protanopia and deuteranopia', () {
      final red = Rgb.parse('#FF0000');
      final green = Rgb.parse('#00FF00');
      final normal = deltaE(red, green);
      for (final vision in [ColorVision.protanopia, ColorVision.deuteranopia]) {
        final simulated = deltaE(
          simulate(red, vision),
          simulate(green, vision),
        );
        expect(simulated, lessThan(normal / 2), reason: '$vision');
      }
    });
  });

  group('deltaE (CIE76)', () {
    test('is zero for the same color and 100 between black and white', () {
      expect(deltaE(Rgb.parse('#336699'), Rgb.parse('#336699')), 0);
      expect(
        deltaE(Rgb.parse('#000000'), Rgb.parse('#FFFFFF')),
        closeTo(100, 0.01),
      );
    });
  });
}
