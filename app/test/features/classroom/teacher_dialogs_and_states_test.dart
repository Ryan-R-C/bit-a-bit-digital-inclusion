import 'dart:async';

import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/class_dates.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';
import '../lessons/module_test_support.dart';

/// The dialogs of the teacher screens and the states other than the happy one
/// (stage 12): guidelines, and what a screen reader is told.

const _offline =
    'Não conseguimos conectar. Confira a internet e tente de novo.';

/// Android's 48 dp minimum for everything but the days of the calendar, which
/// Material lays out 43 dp wide: seven columns in a dialog of fixed width.
/// The same dialog offers typing the date instead. Open question for stage
/// 12; the minimum itself is not lowered.
const _tapTargetsBesidesDays = _BesidesDays();

final class _BesidesDays extends MinimumTapTargetGuideline {
  const _BesidesDays()
    : super(
        size: const Size(48, 48),
        link: 'https://support.google.com/accessibility/android/answer/7101858',
      );

  @override
  bool shouldSkipNode(SemanticsNode node) =>
      // "28, segunda-feira, 28 de dezembro de 2026"
      RegExp(r'^\d{1,2}, ').hasMatch(node.label) || super.shouldSkipNode(node);
}

void main() {
  late FakeTeacherGateway gateway;
  late TestDevice device;

  setUp(() async {
    gateway = FakeTeacherGateway()
      ..hasTeacherSession = true
      ..list = [
        TeacherClass(
          id: 'c1',
          name: '1º A',
          code: ClassCode('ABC234'),
          endsOn: DateTime(2027, 12, 18),
          moduleIds: const [],
        ),
      ]
      ..studentsByClass = {
        'c1': [
          const StudentSummary(id: 's1', nickname: 'Lua', completedLessons: 2),
        ],
      };
    device = await TestDevice.open(extraModule: true);
  });

  final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

  /// Runs [body] on a small phone in both themes, at 100% and 200% text.
  void onEveryVariant(
    String description,
    Future<void> Function(
      WidgetTester tester,
      Future<void> Function({bool settle}) pumpHome,
      double scale,
    )
    body,
  ) {
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('$description, $name theme, text x$scale', (tester) async {
          tester.view
            ..physicalSize = const Size(360, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          await body(
            tester,
            ({bool settle = true}) => pumpShell(
              tester,
              teacher: gateway,
              theme: theme,
              textScale: scale,
              settle: settle,
              overrides: [
                localStorageProvider.overrideWith(
                  (ref) async => device.storage,
                ),
                classClockProvider.overrideWithValue(
                  // 12:00 in São Paulo, 25/12/2026.
                  () => DateTime.utc(2026, 12, 25, 15),
                ),
              ],
            ),
            scale,
          );
          handle.dispose();
        });
      });
    }
  }

  Future<void> check(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await expectGuidelines(tester);
  }

  /// Guidelines skip what is scrolled out of view, so each control is brought
  /// in and checked.
  Future<void> checkEach(WidgetTester tester, List<String> texts) async {
    await check(tester);
    for (final text in texts) {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await check(tester);
    }
  }

  /// A screen reader says [title] when the dialog opens.
  void expectDialogNamed(String title) => expect(
    find.semantics.byPredicate(
      (node) => node.label == title && node.flagsCollection.namesRoute,
    ),
    findsOne,
  );

  void expectButton(WidgetTester tester, String label) => expect(
    tester.getSemantics(find.text(label)),
    isSemantics(label: label, isButton: true, hasTapAction: true),
  );

  /// Some frames of a screen that keeps animating while it waits.
  Future<void> pumpBusy(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> openOptions(WidgetTester tester) async {
    await tapText(tester, '1º A');
    final options = find.byTooltip('Opções de Lua');
    await tester.ensureVisible(options);
    await tester.pumpAndSettle();
    await tester.tap(options);
    await tester.pumpAndSettle();
  }

  onEveryVariant('options of a student', (tester, pumpHome, scale) async {
    await pumpHome();
    await openOptions(tester);

    expectDialogNamed('Opções de Lua');
    const buttons = ['Liberar troca de aparelho', 'Remover da turma', 'Fechar'];
    await checkEach(tester, buttons);
    for (final label in buttons) {
      expectButton(tester, label);
    }
  });

  onEveryVariant('removing a student', (tester, pumpHome, scale) async {
    await pumpHome();
    await openOptions(tester);
    await tapText(tester, 'Remover da turma');

    expectDialogNamed('Remover Lua da turma?');
    // The destructive button says what it does: color is not what tells it
    // apart.
    await checkEach(tester, ['Cancelar', 'Remover']);
    expectButton(tester, 'Cancelar');
    expectButton(tester, 'Remover');
  });

  onEveryVariant('deleting a class', (tester, pumpHome, scale) async {
    await pumpHome();
    await tapText(tester, '1º A');
    await tapText(tester, 'Apagar turma');

    expectDialogNamed('Apagar a turma 1º A?');
    await checkEach(tester, ['Cancelar', 'Apagar']);
    expectButton(tester, 'Cancelar');
    expectButton(tester, 'Apagar');
  });

  Future<void> openPicker(WidgetTester tester) async {
    await tapText(tester, 'Criar turma');
    await tapText(tester, 'Escolher data');
    expect(find.byType(DatePickerDialog), findsOneWidget);
  }

  Finder dateField() => find.descendant(
    of: find.byType(DatePickerDialog),
    matching: find.byType(TextField),
  );

  Future<void> checkCalendar(WidgetTester tester) async {
    expect(tester.takeException(), isNull);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(_tapTargetsBesidesDays));
    // Fails once the days reach 48 dp: then use [check] here.
    await expectLater(tester, doesNotMeetGuideline(androidTapTargetGuideline));
  }

  onEveryVariant('the date picker', (tester, pumpHome, scale) async {
    await pumpHome();
    await openPicker(tester);

    expectDialogNamed('Data de término');
    for (final label in ['Cancelar', 'OK']) {
      expectButton(tester, label);
    }
    // With large text there is only the text entry.
    if (scale > 1) {
      expect(find.byType(CalendarDatePicker), findsNothing);
      await check(tester);
    } else {
      expect(find.byTooltip('Próximo mês'), findsOneWidget);
      await checkCalendar(tester);
      await tester.tap(find.byTooltip('Digitar a data'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Ver o calendário'), findsOneWidget);
      await check(tester);
    }
    expect(
      tester.getSemantics(dateField()),
      isSemantics(label: 'Data de término\ndd/mm/aaaa', isTextField: true),
    );

    for (final (typed, error) in [
      ('31/02/2027', 'Use dd/mm/aaaa.'),
      ('26/01/2028', 'Data fora do período.'),
    ]) {
      await tester.enterText(dateField(), typed);
      await tapText(tester, 'OK');
      expect(find.text(error), findsOneWidget);
      await check(tester);
    }
  });

  onEveryVariant('the classes loading', (tester, pumpHome, scale) async {
    gateway.classesGate = Completer<void>();
    await pumpHome(settle: false);
    await pumpBusy(tester);

    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    await check(tester);
    gateway.classesGate!.complete();
    await tester.pumpAndSettle();
  });

  onEveryVariant('the students loading', (tester, pumpHome, scale) async {
    gateway.studentsGate = Completer<void>();
    await pumpHome();
    await tester.ensureVisible(find.text('1º A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1º A'));
    await pumpBusy(tester);

    await tester.ensureVisible(find.byType(CircularProgressIndicator));
    await tester.pump();
    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    await check(tester);
    gateway.studentsGate!.complete();
    await tester.pumpAndSettle();
  });

  Future<void> submitClass(WidgetTester tester) async {
    final create = find.widgetWithText(AppButton, 'Criar turma');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
  }

  Future<void> fillClass(WidgetTester tester) async {
    await tapText(tester, 'Criar turma');
    await tester.enterText(find.byType(TextField), '2º B');
    await tester.pumpAndSettle();
    await tapText(tester, 'Escolher data');
    final toggle = find.byTooltip('Digitar a data');
    if (toggle.evaluate().isNotEmpty) {
      await tester.tap(toggle);
      await tester.pumpAndSettle();
    }
    await tester.enterText(dateField(), '18/12/2027');
    await tapText(tester, 'OK');
  }

  for (final (state, result, message) in [
    (
      'a refused name',
      const InvalidClassName(),
      'Use um nome com até 40 caracteres.',
    ),
    (
      'a refused date',
      const InvalidEndDate(),
      'Escolha uma data entre amanhã e daqui a 13 meses.',
    ),
  ]) {
    onEveryVariant(state, (tester, pumpHome, scale) async {
      gateway.createResult = result;
      await pumpHome();
      await fillClass(tester);
      await submitClass(tester);
      await tester.pumpAndSettle();

      expect(find.text(message), findsOneWidget);
      await checkEach(tester, [message]);
    });
  }

  onEveryVariant('a class being created, then not', (
    tester,
    pumpHome,
    scale,
  ) async {
    gateway
      ..createGate = Completer<void>()
      ..createFailure = Exception('offline');
    await pumpHome();
    await fillClass(tester);
    await submitClass(tester);
    await pumpBusy(tester);
    await check(tester);

    gateway.createGate!.complete();
    await tester.pumpAndSettle();
    await checkEach(tester, [_offline]);
  });

  onEveryVariant('no catalog, creating and changing modules', (
    tester,
    pumpHome,
    scale,
  ) async {
    device = (await tester.runAsync(
      () => TestDevice.open(withCatalog: false),
    ))!;
    const later = 'Você pode escolher os módulos depois.';
    await pumpHome();
    await tapText(tester, 'Criar turma');
    await checkEach(tester, [later, 'Voltar para suas turmas']);
    await tapText(tester, 'Voltar para suas turmas');

    await tapText(tester, '1º A');
    await tapText(tester, 'Mudar módulos');
    await checkEach(tester, [later, 'Voltar sem salvar']);
  });

  onEveryVariant('modules being saved', (tester, pumpHome, scale) async {
    gateway.actionGate = Completer<void>();
    await pumpHome();
    await tapText(tester, '1º A');
    await tapText(tester, 'Mudar módulos');
    await tester.ensureVisible(find.text('Salvar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await pumpBusy(tester);

    await check(tester);
    gateway.actionGate!.complete();
    await tester.pumpAndSettle();
  });
}
