import 'package:flutter_test/flutter_test.dart';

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
}
