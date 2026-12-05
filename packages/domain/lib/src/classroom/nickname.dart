/// Why a nickname was refused.
enum NicknameError { tooShort, tooLong, spaceAtEnds, invalidCharacters }

/// The only thing that identifies a student (RN-01).
///
/// From 2 to 20 characters: letters (accents included), digits and spaces,
/// with no space at the ends. Unique in the class ignoring case, because a
/// new session is linked to the student by nickname (RN-04). Rules
/// approved on 05/12/2026 (etapa 7).
///
/// Input should be in NFC: a letter followed by a combining accent is two
/// characters and the accent is refused.
final class Nickname {
  factory Nickname(String value) {
    final error = validate(value);
    if (error != null) {
      throw FormatException('Invalid nickname: ${error.name}.', value);
    }
    return Nickname._(value);
  }

  const Nickname._(this.value);

  static const minLength = 2;
  static const maxLength = 20;

  /// Latin letters (A-Z and Latin-1 accented letters, without × and ÷),
  /// digits and the plain space.
  static final _allowed = RegExp(r'^[A-Za-z0-9À-ÖØ-öø-ÿ ]+$');

  final String value;

  /// Returns why [value] is not a valid nickname, or null when it is.
  static NicknameError? validate(String value) {
    final length = value.runes.length;
    if (length < minLength) return NicknameError.tooShort;
    if (length > maxLength) return NicknameError.tooLong;
    if (value != value.trim()) return NicknameError.spaceAtEnds;
    if (!_allowed.hasMatch(value)) return NicknameError.invalidCharacters;
    return null;
  }

  String get _key => value.toLowerCase();

  /// Whether no nickname in [taken] is the same, ignoring case.
  bool isAvailableAmong(Iterable<Nickname> taken) =>
      !taken.any((other) => other == this);

  @override
  bool operator ==(Object other) => other is Nickname && other._key == _key;

  @override
  int get hashCode => _key.hashCode;

  @override
  String toString() => 'Nickname($value)';
}
