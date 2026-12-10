import 'package:domain/domain.dart';
import 'package:test/test.dart';

/// Nickname rules approved by the stakeholder, on Ryan's behalf, on
/// 05/12/2026 (etapa 7), following RN-01 and RN-04.
void main() {
  group('RN-01 nickname format', () {
    test('accepts letters with accents, digits and inner spaces', () {
      for (final valid in ['Jo', 'João 2', 'Ângela', 'Lu Ça 17', 'ÿÀ']) {
        expect(Nickname.validate(valid), isNull, reason: valid);
        expect(Nickname(valid).value, valid);
      }
    });

    test('2 to 20 characters', () {
      expect(Nickname.validate('A'), NicknameError.tooShort);
      expect(Nickname.validate(''), NicknameError.tooShort);
      expect(Nickname.validate('A' * 20), isNull);
      expect(Nickname.validate('É' * 21), NicknameError.tooLong);
    });

    test('no spaces at the ends', () {
      expect(Nickname.validate(' Ana'), NicknameError.spaceAtEnds);
      expect(Nickname.validate('Ana '), NicknameError.spaceAtEnds);
    });

    test('only letters, digits and spaces', () {
      for (final invalid in [
        'ana@mail.com',
        'Ana_1',
        'Ana-Clara',
        'Ana\tB',
        'Ana😀',
        'Ana.',
      ]) {
        expect(
          Nickname.validate(invalid),
          NicknameError.invalidCharacters,
          reason: invalid,
        );
      }
    });

    test('an invalid nickname cannot be built', () {
      expect(() => Nickname('A'), throwsA(isA<FormatException>()));
    });
  });

  group('RN-04 nickname is unique in the class, ignoring case', () {
    final taken = [Nickname('João'), Nickname('Bia 2')];

    test('the same nickname in another case is taken', () {
      expect(Nickname('JOÃO').isAvailableAmong(taken), isFalse);
      expect(Nickname('bia 2').isAvailableAmong(taken), isFalse);
    });

    test('a different nickname is available', () {
      expect(Nickname('Joana').isAvailableAmong(taken), isTrue);
    });

    test('nicknames compare ignoring case', () {
      expect(Nickname('ÉRIKA'), Nickname('érika'));
      expect(Nickname('ÉRIKA').hashCode, Nickname('érika').hashCode);
      expect(Nickname('Erika'), isNot(Nickname('Érika')));
    });
  });

  group('student and class', () {
    test('a student has only a nickname and a class (RN-01)', () {
      final student = Student(nickname: Nickname('Bia'), classroomId: 'c1');

      expect(student.nickname.value, 'Bia');
      expect(student.classroomId, 'c1');
    });

    test('a class has a code, its modules and an end date (RN-37, RN-41)', () {
      final classroom = Classroom(
        id: 'c1',
        code: ClassCode('ABC234'),
        moduleIds: const ['history'],
        endsOn: DateTime.utc(2027, 12, 15),
      );

      expect(classroom.moduleIds, ['history']);
      expect(classroom.code.display, 'ABC-234');
      expect(classroom.endsOn.year, 2027);
    });
  });

  group('RN-41 end date', () {
    test('at most 13 months after the class is created', () {
      expect(
        Classroom.latestEndFor(DateTime.utc(2026, 12, 9)),
        DateTime.utc(2028, 1, 9),
      );
    });

    test('clamps to the last day of a shorter month, like the database', () {
      expect(
        Classroom.latestEndFor(DateTime.utc(2027, 1, 31)),
        DateTime.utc(2028, 2, 29),
      );
      expect(
        Classroom.latestEndFor(DateTime.utc(2026, 1, 31)),
        DateTime.utc(2027, 2, 28),
      );
    });

    test('ignores the time of day', () {
      expect(
        Classroom.latestEndFor(DateTime.utc(2026, 3, 5, 23, 59)),
        DateTime.utc(2027, 4, 5),
      );
    });
  });
}
