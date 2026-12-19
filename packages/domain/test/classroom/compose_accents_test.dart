import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  group('composeLatinAccents', () {
    test('composes every mark with its letters', () {
      const cases = {
        'A\u0300E\u0300I\u0300O\u0300U\u0300': 'ÀÈÌÒÙ',
        'a\u0300e\u0300i\u0300o\u0300u\u0300': 'àèìòù',
        'A\u0301E\u0301I\u0301O\u0301U\u0301Y\u0301': 'ÁÉÍÓÚÝ',
        'a\u0301e\u0301i\u0301o\u0301u\u0301y\u0301': 'áéíóúý',
        'A\u0302E\u0302I\u0302O\u0302U\u0302': 'ÂÊÎÔÛ',
        'a\u0302e\u0302i\u0302o\u0302u\u0302': 'âêîôû',
        'A\u0303N\u0303O\u0303': 'ÃÑÕ',
        'a\u0303n\u0303o\u0303': 'ãñõ',
        'A\u0308E\u0308I\u0308O\u0308U\u0308': 'ÄËÏÖÜ',
        'a\u0308e\u0308i\u0308o\u0308u\u0308y\u0308': 'äëïöüÿ',
        'C\u0327c\u0327': 'Çç',
      };
      cases.forEach((input, expected) {
        expect(composeLatinAccents(input), expected);
      });
    });

    test('leaves text without combining marks as it is', () {
      expect(composeLatinAccents('João 7 ção'), 'João 7 ção');
      expect(composeLatinAccents(''), '');
    });

    test('keeps pairs it does not know', () {
      expect(composeLatinAccents('x\u0301'), 'x\u0301');
      expect(composeLatinAccents('\u0301a'), '\u0301a');
      expect(composeLatinAccents('b\u0327'), 'b\u0327');
      expect(composeLatinAccents('a\u0327'), 'a\u0327');
    });

    test('keeps characters outside the BMP', () {
      expect(composeLatinAccents('a😀e\u0301'), 'a😀é');
    });

    test('RN-50 a decomposed nickname becomes valid', () {
      const typed = 'Jose\u0301 Ma\u0303e';
      expect(Nickname.validate(typed), NicknameError.invalidCharacters);
      expect(Nickname.validate(composeLatinAccents(typed)), isNull);
    });
  });
}
