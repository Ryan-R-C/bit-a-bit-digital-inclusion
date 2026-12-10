import 'dart:math';

import 'package:domain/domain.dart';
import 'package:test/test.dart';

/// Class code format approved by the stakeholder, on Ryan's behalf, on
/// 09/12/2026 (etapa 13): 6 characters with no look-alikes, shown as
/// ABC-234 (RN-02, RN-37).
void main() {
  group('alphabet', () {
    test('has 31 characters and no look-alikes', () {
      expect(ClassCode.alphabet.length, 31);
      for (final ambiguous in ['0', 'O', '1', 'I', 'L']) {
        expect(ClassCode.alphabet.contains(ambiguous), isFalse);
      }
      expect(ClassCode.alphabet.split('').toSet().length, 31);
    });
  });

  group('parse', () {
    test('accepts the code with or without hyphen, in any case', () {
      for (final input in ['ABC234', 'abc-234', ' Abc 234 ', 'aBc-2 34']) {
        expect(ClassCode.tryParse(input)?.value, 'ABC234', reason: input);
      }
    });

    test('refuses wrong length', () {
      for (final input in ['', 'ABC23', 'ABC2345', '---']) {
        expect(ClassCode.tryParse(input), isNull, reason: input);
      }
    });

    test('refuses look-alikes and other characters', () {
      for (final input in ['ABC230', 'ABO234', 'AB1234', 'ABI234', 'ABL234']) {
        expect(ClassCode.tryParse(input), isNull, reason: input);
      }
      for (final input in ['ABC_34', 'ÁBC234', 'ABC.34']) {
        expect(ClassCode.tryParse(input), isNull, reason: input);
      }
    });

    test('the constructor throws on an invalid code', () {
      expect(() => ClassCode('AB'), throwsFormatException);
      expect(ClassCode('xyz-789').value, 'XYZ789');
    });
  });

  group('display', () {
    test('is shown as ABC-234', () {
      expect(ClassCode('abc234').display, 'ABC-234');
      expect(ClassCode('ABC234').toString(), 'ClassCode(ABC-234)');
    });
  });

  group('generate', () {
    test('always gives a valid code from the alphabet', () {
      final random = Random(7);
      for (var i = 0; i < 500; i++) {
        final code = ClassCode.generate(random);
        expect(code.value.length, ClassCode.length);
        expect(ClassCode.tryParse(code.value), code);
      }
    });

    test('uses every character of the alphabet', () {
      final random = Random(1);
      final seen = <String>{};
      for (var i = 0; i < 200; i++) {
        seen.addAll(ClassCode.generate(random).value.split(''));
      }
      expect(seen, ClassCode.alphabet.split('').toSet());
    });
  });

  test('equality is by normalized value', () {
    expect(ClassCode('abc-234'), ClassCode('ABC234'));
    expect(ClassCode('abc-234').hashCode, ClassCode('ABC234').hashCode);
    expect(ClassCode('ABC234') == ClassCode('ABC235'), isFalse);
  });
}
