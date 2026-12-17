import 'dart:math';

/// The code a student types to enter a class (RN-02, RN-37).
///
/// Six characters from an alphabet without look-alikes (no 0, O, 1, I or
/// L), shown as `ABC-234`. Students may type it in any case, with or
/// without the hyphen and spaces. Format approved on 09/12/2026 (etapa 13).
/// The database generates the codes and accepts one only while its class
/// is active.
final class ClassCode {
  factory ClassCode(String input) {
    final code = tryParse(input);
    if (code == null) throw FormatException('Invalid class code.', input);
    return code;
  }

  const ClassCode._(this.value);

  static const length = 6;

  /// Digits 2-9 and the letters A-Z without I, L and O.
  static const alphabet = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';

  /// The normalized code: six uppercase characters, no hyphen.
  final String value;

  /// Reads what the student typed, or returns null if it is not a code.
  static ClassCode? tryParse(String input) {
    final normalized = input.replaceAll(RegExp('[ -]'), '').toUpperCase();
    if (normalized.length != length) return null;
    for (final char in normalized.split('')) {
      if (!alphabet.contains(char)) return null;
    }
    return ClassCode._(normalized);
  }

  /// A new random code. Use [Random.secure] outside tests.
  static ClassCode generate(Random random) => ClassCode._(
        String.fromCharCodes(
          List.generate(
            length,
            (_) => alphabet.codeUnitAt(random.nextInt(alphabet.length)),
          ),
        ),
      );

  /// The code as shown to people: `ABC-234`.
  String get display => '${value.substring(0, 3)}-${value.substring(3)}';

  @override
  bool operator ==(Object other) => other is ClassCode && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => 'ClassCode($display)';
}
