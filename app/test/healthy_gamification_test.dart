import 'dart:io';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

/// Terms from the "Do not use" column (formerly "Não usar") of "Healthy
/// gamification" in docs/questoes-de-produto.md (also CLAUDE.md, rule 1):
/// random reward boxes, daily streaks that punish, individual ranking,
/// purchases, ads and virtual coins. Each one is matched as a whole word or
/// phrase, ignoring case, accents and spacing. "sequência" alone is allowed,
/// because the lessons speak of a sequence of steps; only the daily-streak
/// phrases are out.
const forbiddenTerms = <String>[
  // Individual ranking.
  'ranking',
  'rankings',
  'placar',
  'placares',
  'classificação',
  'classificações',
  'líder',
  'líderes',
  // Purchases.
  'loja',
  'lojas',
  'comprar',
  'compre',
  'compra',
  'compras',
  'comprou',
  // Virtual coins.
  'moeda',
  'moedas',
  // Ads.
  'anúncio',
  'anúncios',
  // Random reward boxes.
  'baú',
  'baús',
  'caixa surpresa',
  'caixas surpresa',
  'caixa misteriosa',
  'caixa de recompensa',
  'caixas de recompensa',
  'recompensa aleatória',
  'prêmio aleatório',
  'prêmios aleatórios',
  // Daily streaks that punish.
  'sequência de dias',
  'sequência diária',
  'dias seguidos',
  'dias consecutivos',
  'ofensiva',
  'streak',
  'perdeu a sequência',
];

/// A string literal in Dart source: the line it starts on and its text as
/// written, with each `${...}` interpolation replaced by a space.
typedef StringLiteral = ({int line, String text});

/// Every string literal in [source], comments skipped. Identifiers and keys
/// are in English (CLAUDE.md, rule 7), so Portuguese in a literal is text
/// that the student or the teacher reads.
List<StringLiteral> stringLiterals(String source) {
  final lexer = _StringLexer(source)..readCode(untilBrace: false);
  return lexer.found;
}

/// The [forbiddenTerms] that [text] uses, in the order of that list.
List<String> forbiddenTermsIn(String text) {
  final folded = _fold(text);
  return [
    for (final MapEntry(key: term, value: pattern) in _termPatterns.entries)
      if (pattern.hasMatch(folded)) term,
  ];
}

/// Whether [medal] is earned by coming back day after day, which RN-30 and
/// the "Do not use" list rule out. The switch is exhaustive over the sealed
/// [Medal], so a new kind of medal has to be classified here to compile.
bool dependsOnDailyStreak(Medal medal) => switch (medal) {
  ModuleCompletedMedal() => false,
  PerfectLessonMedal() => false,
  FullNarrationMedal() => false,
};

final _termPatterns = <String, RegExp>{
  for (final term in forbiddenTerms)
    term: RegExp('(?<![a-z0-9])${RegExp.escape(_fold(term))}(?![a-z0-9])'),
};

/// Lower case, without accents and with each run of spaces as one space.
String _fold(String text) {
  const accented = 'áàâãäéèêëíìîïóòôõöúùûüç';
  const plain = 'aaaaaeeeeiiiiooooouuuuc';
  final buffer = StringBuffer();
  for (final char in text.toLowerCase().split('')) {
    final index = accented.indexOf(char);
    buffer.write(index < 0 ? char : plain[index]);
  }
  return buffer.toString().replaceAll(RegExp(r'\s+'), ' ');
}

final class _StringLexer {
  _StringLexer(this.source);

  final String source;
  final found = <StringLiteral>[];
  var _index = 0;
  var _line = 1;

  bool get _atEnd => _index >= source.length;

  bool _at(String text) => source.startsWith(text, _index);

  void _advance([int count = 1]) {
    for (var i = 0; i < count && !_atEnd; i++) {
      if (source[_index] == '\n') _line++;
      _index++;
    }
  }

  bool get _afterIdentifier =>
      _index > 0 && RegExp(r'[\w$]').hasMatch(source[_index - 1]);

  /// Reads code up to the end of [source] or, with [untilBrace], up to the
  /// `}` that closes the interpolation being read.
  void readCode({required bool untilBrace}) {
    var depth = 0;
    while (!_atEnd) {
      if (_at('//')) {
        while (!_atEnd && !_at('\n')) {
          _advance();
        }
      } else if (_at('/*')) {
        _skipBlockComment();
      } else if (_at("'") || _at('"')) {
        _readString(raw: false);
      } else if ((_at("r'") || _at('r"')) && !_afterIdentifier) {
        _advance();
        _readString(raw: true);
      } else if (_at('{')) {
        depth++;
        _advance();
      } else if (_at('}') && untilBrace && depth == 0) {
        _advance();
        return;
      } else {
        if (_at('}')) depth--;
        _advance();
      }
    }
  }

  void _skipBlockComment() {
    var depth = 0;
    while (!_atEnd) {
      if (_at('/*')) {
        depth++;
        _advance(2);
      } else if (_at('*/')) {
        depth--;
        _advance(2);
        if (depth == 0) return;
      } else {
        _advance();
      }
    }
  }

  void _readString({required bool raw}) {
    final line = _line;
    final quote = _at("'''") || _at('"""')
        ? source.substring(_index, _index + 3)
        : source[_index];
    _advance(quote.length);
    final text = StringBuffer();
    while (!_atEnd && !_at(quote)) {
      if (quote.length == 1 && _at('\n')) break;
      if (!raw && _at('\\') && _index + 1 < source.length) {
        text.write(source.substring(_index, _index + 2));
        _advance(2);
      } else if (!raw && _at(r'${')) {
        _advance(2);
        readCode(untilBrace: true);
        text.write(' ');
      } else {
        text.write(source[_index]);
        _advance();
      }
    }
    if (_at(quote)) _advance(quote.length);
    found.add((line: line, text: text.toString()));
  }
}

void main() {
  group('stringLiterals', () {
    test('reads single, double, triple-quoted and raw strings', () {
      const source = '''
const a = 'Trilha';
const b = "Medalhas";
const c = r'Leitura';
const d = \'\'\'
Primeira linha
segunda linha\'\'\';
''';

      expect(stringLiterals(source), [
        (line: 1, text: 'Trilha'),
        (line: 2, text: 'Medalhas'),
        (line: 3, text: 'Leitura'),
        (line: 4, text: '\nPrimeira linha\nsegunda linha'),
      ]);
    });

    test('skips line, doc and nested block comments', () {
      const source = '''
// Sem ranking aqui.
/// Nada de loja.
/* Sem /* moedas */ nem anúncios. */
const a = 'Trilha'; // 'baú'
''';

      expect(stringLiterals(source), [(line: 4, text: 'Trilha')]);
    });

    test('keeps escaped quotes inside a string', () {
      const source = r"const a = 'Olha a \'Trilha\' aqui';";

      expect(stringLiterals(source).single.text, r"Olha a \'Trilha\' aqui");
    });

    test('reads strings inside an interpolation and around it', () {
      const source = r'''
final a = 'Olá, ${name}! ${label('Compre já')} e $count';
''';

      final texts = stringLiterals(source).map((s) => s.text).toList();

      expect(texts, contains('Compre já'));
      expect(texts.where((t) => t.startsWith('Olá, ')), hasLength(1));
      expect(texts.firstWhere((t) => t.startsWith('Olá')), contains(' e '));
    });
  });

  group('forbiddenTermsIn', () {
    test('flags terms from the "Não usar" list', () {
      expect(forbiddenTermsIn('Você subiu no ranking!'), ['ranking']);
      expect(forbiddenTermsIn('Compre moedas'), ['compre', 'moedas']);
      expect(forbiddenTermsIn('Abra o baú'), ['baú']);
      expect(forbiddenTermsIn('Ganhe uma caixa surpresa'), ['caixa surpresa']);
      expect(forbiddenTermsIn('7 dias seguidos!'), ['dias seguidos']);
      expect(forbiddenTermsIn('Você perdeu a sequência'), [
        'perdeu a sequência',
      ]);
    });

    test('ignores case, accents and repeated spaces', () {
      expect(forbiddenTermsIn('SEM ANUNCIOS'), ['anúncios']);
      expect(forbiddenTermsIn('Classificacao da turma'), ['classificação']);
      expect(forbiddenTermsIn('Dias\n  seguidos'), ['dias seguidos']);
    });

    test('accepts the words the app does use', () {
      expect(forbiddenTermsIn('Trilha'), isEmpty);
      expect(forbiddenTermsIn('Medalhas'), isEmpty);
      expect(forbiddenTermsIn('Pontos e nível'), isEmpty);
      expect(forbiddenTermsIn('Meta da turma'), isEmpty);
      expect(forbiddenTermsIn('Uma sequência de passos'), isEmpty);
    });

    test('does not flag a term inside another word', () {
      expect(forbiddenTermsIn('Comprador'), isEmpty);
      expect(forbiddenTermsIn('Sorvete de baunilha'), isEmpty);
      expect(forbiddenTermsIn('Rankings'), ['rankings']);
    });
  });

  test('no medal depends on a daily streak (RN-30)', () {
    final medals = {
      ...availableMedals(const <Module>[]),
      const ModuleCompletedMedal('modulo'),
    };

    expect(medals, hasLength(3));
    expect(medals.where(dependsOnDailyStreak), isEmpty);
  });

  test('no interface text uses a "Não usar" term', () {
    final files = [
      for (final root in ['lib', '../packages/design_system/lib'])
        ...Directory(root)
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart')),
    ];
    final texts = <String>[];
    final hits = <String>[];
    for (final file in files) {
      for (final (:line, :text) in stringLiterals(file.readAsStringSync())) {
        texts.add(text);
        for (final term in forbiddenTermsIn(text)) {
          hits.add('${file.path}:$line: "$term" in "$text"');
        }
      }
    }

    expect(texts, containsAll(['Trilha', 'Medalhas']));
    expect(hits, isEmpty);
  });
}
