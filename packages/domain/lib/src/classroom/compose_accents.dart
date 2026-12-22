/// Latin-1 letters by the combining mark that builds them, so a nickname
/// typed as letter + accent becomes the single character the nickname rule
/// accepts (RN-50, NFC for the Latin-1 accents).
const _composed = <int, Map<String, String>>{
  0x0300: {
    'A': 'À',
    'E': 'È',
    'I': 'Ì',
    'O': 'Ò',
    'U': 'Ù',
    'a': 'à',
    'e': 'è',
    'i': 'ì',
    'o': 'ò',
    'u': 'ù',
  },
  0x0301: {
    'A': 'Á',
    'E': 'É',
    'I': 'Í',
    'O': 'Ó',
    'U': 'Ú',
    'Y': 'Ý',
    'a': 'á',
    'e': 'é',
    'i': 'í',
    'o': 'ó',
    'u': 'ú',
    'y': 'ý',
  },
  0x0302: {
    'A': 'Â',
    'E': 'Ê',
    'I': 'Î',
    'O': 'Ô',
    'U': 'Û',
    'a': 'â',
    'e': 'ê',
    'i': 'î',
    'o': 'ô',
    'u': 'û',
  },
  0x0303: {'A': 'Ã', 'N': 'Ñ', 'O': 'Õ', 'a': 'ã', 'n': 'ñ', 'o': 'õ'},
  0x0308: {
    'A': 'Ä',
    'E': 'Ë',
    'I': 'Ï',
    'O': 'Ö',
    'U': 'Ü',
    'a': 'ä',
    'e': 'ë',
    'i': 'ï',
    'o': 'ö',
    'u': 'ü',
    'y': 'ÿ',
  },
  0x0327: {'C': 'Ç', 'c': 'ç'},
};

/// Composes a Latin letter followed by a combining accent (grave U+0300,
/// acute U+0301, circumflex U+0302, tilde U+0303, diaeresis U+0308 or
/// cedilla U+0327) into the single Latin-1 character, as Unicode NFC does
/// for them. Dart has no NFC built in, and some keyboards and phones type
/// accents this way. Everything else stays as it is.
String composeLatinAccents(String text) {
  final out = StringBuffer();
  final runes = text.runes.toList();
  var i = 0;
  while (i < runes.length) {
    final letter = String.fromCharCode(runes[i]);
    final mark = i + 1 < runes.length ? _composed[runes[i + 1]] : null;
    final composed = mark?[letter];
    if (composed != null) {
      out.write(composed);
      i += 2;
    } else {
      out.write(letter);
      i++;
    }
  }
  return out.toString();
}
