import 'package:flutter_test/flutter_test.dart';

import 'challenge_fakes.dart';
import 'challenge_screen_test.dart' show screen, semanticsLabel, tapText;

/// What a screen reader gets on the challenge screen: names, states and
/// actions of each control (stage 12, "labels, reading order and
/// announcements").
void main() {
  testWidgets('a miss is announced with the word and the right answer', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await Harness().pump(tester, screen);

    await tapText(tester, 'Resposta B');
    expect(
      tester.getSemantics(find.bySemanticsLabel('Resposta B')),
      isSemantics(isSelected: true, isInMutuallyExclusiveGroup: true),
    );
    await tapText(tester, 'Confirmar');

    expect(
      tester.getSemantics(
        find.bySemanticsLabel(RegExp('^Ainda não\nResposta certa')),
      ),
      isSemantics(
        label: 'Ainda não\nResposta certa: Resposta A\nExplicação um.',
        isLiveRegion: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('image options take focus like the text options', (tester) async {
    final handle = tester.ensureSemantics();
    await Harness().pump(tester, screen);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Resposta A')),
      isSemantics(isFocusable: true, hasFocusAction: true),
    );

    await tapText(tester, 'Resposta A');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');

    for (final alt in ['Seta para cima', 'Seta para baixo']) {
      expect(
        tester.getSemantics(find.bySemanticsLabel(alt)),
        isSemantics(
          isButton: true,
          isEnabled: true,
          isFocusable: true,
          hasFocusAction: true,
          hasTapAction: true,
          isInMutuallyExclusiveGroup: true,
        ),
        reason: alt,
      );
    }
    await tester.tap(semanticsLabel('Seta para cima'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Seta para cima')),
      isSemantics(isSelected: true),
    );
    handle.dispose();
  });

  testWidgets('a chosen word says that a tap takes it out', (tester) async {
    final handle = tester.ensureSemantics();
    await Harness().pump(tester, screen);
    await tapText(tester, 'Resposta A');
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');
    await tester.tap(semanticsLabel('Seta para cima'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Confirmar');
    await tapText(tester, 'Próxima');

    await tapText(tester, 'UCLA');

    // The answer row comes first, then the word bank, where "UCLA" is now
    // used up.
    final words = find.bySemanticsLabel('UCLA');
    expect(words, findsNWidgets(2));
    expect(
      tester.getSemantics(words.first),
      isSemantics(isButton: true, isEnabled: true, hint: 'Toque para tirar'),
    );
    expect(
      tester.getSemantics(words.last),
      isSemantics(isButton: true, isEnabled: false),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Sua resposta')),
      isSemantics(hint: ''),
    );
    handle.dispose();
  });
}
