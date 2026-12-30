import 'package:design_system/design_system.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';

void main() {
  group('AppButton', () {
    testWidgets('calls onPressed and is at least 56 dp tall', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        AppButton(label: 'Continuar', onPressed: () => taps++),
      );
      await tester.tap(find.text('Continuar'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(56),
      );
    });

    testWidgets('null onPressed is announced as disabled', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const AppButton(label: 'Continuar', onPressed: null),
      );
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        isSemantics(label: 'Continuar', isButton: true, isEnabled: false),
      );
      semantics.dispose();
    });

    testWidgets('the label wraps at 200% instead of overflowing', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        AppButton(
          label: 'Baixar o módulo para estudar sem internet',
          onPressed: () {},
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(FilledButton)).height, greaterThan(56));
    });

    testWidgets('keyboard focus shows the focus ring', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpComponent(
        tester,
        AppButton(label: 'Continuar', onPressed: () {}, focusNode: node),
      );
      AppFocusRing ring() => tester.widget(find.byType(AppFocusRing));
      expect(ring().focused, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(node.hasFocus, isTrue);
      expect(ring().focused, isTrue);
    });

    testWidgets('touch focus shows no focus ring', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(() {
        FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic;
      });
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpComponent(
        tester,
        AppButton(label: 'Continuar', onPressed: () {}, focusNode: node),
      );
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      AppFocusRing ring() => tester.widget(find.byType(AppFocusRing));
      expect(ring().focused, isFalse);
    });
  });

  group('focus ring by input mode', () {
    Future<void> pumpField(WidgetTester tester, FocusNode node) =>
        pumpComponent(
          tester,
          AppButton(label: 'Continuar', onPressed: () {}, focusNode: node),
        );
    AppFocusRing ring(WidgetTester tester) =>
        tester.widget(find.byType(AppFocusRing));

    tearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );

    testWidgets('no ring when focused in touch mode', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpField(tester, node);
      node.requestFocus();
      await tester.pump();
      expect(node.hasFocus, isTrue);
      expect(ring(tester).focused, isFalse);
    });

    testWidgets('ring when focused in keyboard mode', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpField(tester, node);
      node.requestFocus();
      await tester.pump();
      expect(ring(tester).focused, isTrue);
    });

    testWidgets('reacts when the mode changes while focused', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpField(tester, node);
      node.requestFocus();
      await tester.pump();
      expect(ring(tester).focused, isFalse);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await tester.pump();
      expect(ring(tester).focused, isTrue);
    });
  });

  group('AppAnswerOption', () {
    testWidgets('one semantics node with the selected state', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        AppAnswerOption(
          label: 'Opção A',
          state: AnswerOptionState.selected,
          onPressed: () {},
        ),
      );
      expect(
        tester.getSemantics(find.byType(AppAnswerOption)),
        isSemantics(
          label: 'Opção A',
          isButton: true,
          isSelected: true,
          isEnabled: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('confirmed states are written, not only colored', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        const Column(
          children: [
            AppAnswerOption(label: 'A', state: AnswerOptionState.correct),
            AppAnswerOption(label: 'B', state: AnswerOptionState.notYet),
          ],
        ),
      );
      expect(find.text('Certo'), findsOneWidget);
      expect(find.text('Ainda não'), findsOneWidget);
    });

    testWidgets('disabled ignores taps', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        AppAnswerOption(
          label: 'Opção A',
          state: AnswerOptionState.disabled,
          onPressed: () => taps++,
        ),
      );
      await tester.tap(find.text('Opção A'));
      expect(taps, 0);
    });
  });

  group('AppTextField', () {
    testWidgets('shows a counter only when given one', (tester) async {
      await pumpComponent(
        tester,
        AppTextField(
          labelText: 'Nome',
          maxLength: 40,
          buildCounter: (
            context, {
            required currentLength,
            required isFocused,
            required maxLength,
          }) => Text('$currentLength/$maxLength'),
        ),
      );
      expect(find.text('0/40'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Lua');
      await tester.pump();
      expect(find.text('3/40'), findsOneWidget);
    });

    testWidgets('label and error are read by screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const AppTextField(
          labelText: 'Apelido',
          errorText: 'Use de 2 a 20 letras ou números.',
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Apelido')), findsOneWidget);
      expect(find.text('Use de 2 a 20 letras ou números.'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a long helper is never cut at 200% text', (tester) async {
      const helper =
          '6 letras e números, como o professor mostrou. Pode digitar com ou '
          'sem o hífen, em maiúsculas ou minúsculas.';
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        const AppTextField(labelText: 'Código da turma', helperText: helper),
        textScale: 2,
        width: 360,
      );
      final paragraph = tester.renderObject<RenderParagraph>(find.text(helper));
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(find.bySemanticsLabel(helper), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('can hide a password and ask for autofill', (tester) async {
      await pumpComponent(
        tester,
        const AppTextField(
          labelText: 'Senha',
          obscureText: true,
          autofillHints: [AutofillHints.password],
        ),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.autofillHints, [AutofillHints.password]);
    });

    testWidgets('shows the text and asks for no autofill by default', (
      tester,
    ) async {
      await pumpComponent(tester, const AppTextField(labelText: 'Apelido'));
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isFalse);
      expect(field.autofillHints, isEmpty);
    });

    testWidgets('typing calls onChanged', (tester) async {
      String? value;
      await pumpComponent(
        tester,
        AppTextField(labelText: 'Código da turma', onChanged: (v) => value = v),
      );
      await tester.enterText(find.byType(TextField), 'ABC-234');
      expect(value, 'ABC-234');
    });
  });

  testWidgets('AppFeedbackPanel is a live region with the word', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const AppFeedbackPanel(
        kind: AppFeedbackPanelKind.notYet,
        message: 'Explicação.',
      ),
    );
    expect(find.text('Ainda não'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(AppFeedbackPanel)),
      isSemantics(isLiveRegion: true),
    );
    semantics.dispose();
  });

  testWidgets('AppProgressBar writes and announces the percentage', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      const AppProgressBar(value: 0.4, label: 'Progresso do módulo'),
    );
    expect(find.text('40%'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(AppProgressBar)),
      isSemantics(label: 'Progresso do módulo', value: '40%'),
    );
    semantics.dispose();
  });

  testWidgets('AppMedal says whether it was earned', (tester) async {
    await pumpComponent(
      tester,
      const Column(
        children: [
          AppMedal(kind: MedalKind.narration, state: MedalState.earned),
          AppMedal(
            kind: MedalKind.lessonPerfect,
            state: MedalState.locked,
            description: 'Chegue a 100% numa lição.',
          ),
        ],
      ),
    );
    expect(find.text('Conquistada'), findsOneWidget);
    expect(find.text('A conquistar'), findsOneWidget);
    expect(find.text('Chegue a 100% numa lição.'), findsOneWidget);
  });

  group('AppModuleCard', () {
    testWidgets('shows the state and progress in words', (tester) async {
      await pumpComponent(
        tester,
        AppModuleCard(
          title: 'Módulo',
          state: ModuleCardState.inProgress,
          progress: 0.4,
          onTap: () {},
        ),
      );
      expect(find.text('Em andamento · 40%'), findsOneWidget);
    });

    testWidgets('a done module can be opened again', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        AppModuleCard(
          title: 'Módulo',
          state: ModuleCardState.done,
          onTap: () => taps++,
        ),
      );
      expect(find.text('Concluído'), findsOneWidget);
      await tester.tap(find.text('Módulo'));
      expect(taps, 1);
    });

    testWidgets('is at least 72 dp tall', (tester) async {
      await pumpComponent(
        tester,
        const AppModuleCard(title: 'M', state: ModuleCardState.notDownloaded),
      );
      expect(
        tester.getSize(find.byType(AppModuleCard)).height,
        greaterThanOrEqualTo(72),
      );
    });
  });

  group('AppLessonCard', () {
    testWidgets('a blocked lesson ignores taps and says why (RN-27)', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await pumpComponent(
        tester,
        AppLessonCard(
          title: 'Lição 2',
          state: LessonCardState.blocked,
          onTap: () => taps++,
        ),
      );
      await tester.tap(find.text('Lição 2'));
      expect(taps, 0);
      expect(find.text('Bloqueada: conclua a lição anterior'), findsOneWidget);
      final node = tester.getSemantics(find.byType(AppLessonCard));
      expect(node.label, contains('Bloqueada'));
      expect(node, isSemantics(hasTapAction: false));
      semantics.dispose();
    });

    testWidgets('done and available lessons open', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        Column(
          children: [
            AppLessonCard(
              title: 'Feita',
              state: LessonCardState.done,
              onTap: () => taps++,
            ),
            AppLessonCard(
              title: 'Aberta',
              state: LessonCardState.available,
              onTap: () => taps++,
            ),
          ],
        ),
      );
      await tester.tap(find.text('Feita'));
      await tester.tap(find.text('Aberta'));
      expect(taps, 2);
      expect(find.text('Concluída'), findsOneWidget);
    });
  });

  testWidgets('AppNavigationBar reports the tapped destination', (
    tester,
  ) async {
    int? selected;
    await pumpComponent(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: AppNavigationBar(
          currentIndex: 0,
          onDestinationSelected: (index) => selected = index,
        ),
      ),
      scroll: false,
    );
    for (final label in ['Trilha', 'Medalhas', 'Leitura']) {
      expect(find.text(label), findsOneWidget);
    }
    await tester.tap(find.text('Leitura'));
    expect(selected, 2);
  });
}
