import 'dart:async';

import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/class_code_screen.dart';
import 'package:app/features/classroom/presentation/class_dates.dart';
import 'package:app/features/classroom/presentation/create_class_screen.dart';
import 'package:app/features/classroom/presentation/teacher_home_screen.dart';
import 'package:app/features/lessons/data/data_providers.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';
import '../lessons/module_test_support.dart';

const _offline =
    'Não conseguimos conectar. Confira a internet e tente de novo.';
const _noName = 'Digite um nome para a turma.';
const _noDate = 'Escolha a data de término da turma.';
const _refusedName = 'Use um nome com até 40 caracteres.';
const _refusedDate = 'Escolha uma data entre amanhã e daqui a 13 meses.';
const _deletion = 'A turma e o progresso dos alunos são apagados nessa data.';
const _later = 'Você pode escolher os módulos depois.';
const _dictate = 'Mostre ou dite este código para os alunos entrarem na turma.';

void main() {
  late FakeTeacherGateway gateway;
  late TestDevice device;
  late DateTime now;

  setUp(() async {
    gateway = FakeTeacherGateway()..hasTeacherSession = true;
    device = await TestDevice.open(extraModule: true);
    // 12:00 in São Paulo, 25/12/2026.
    now = DateTime.utc(2026, 12, 25, 15);
  });

  Future<void> pumpHome(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
  }) => pumpShell(
    tester,
    teacher: gateway,
    theme: theme,
    textScale: textScale,
    overrides: [
      localStorageProvider.overrideWith((ref) async => device.storage),
      classClockProvider.overrideWithValue(() => now),
    ],
  );

  Future<void> openCreate(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
  }) async {
    await pumpHome(tester, theme: theme, textScale: textScale);
    await tapText(tester, 'Criar turma');
    expect(find.byType(CreateClassScreen), findsOneWidget);
  }

  Finder createButton() => find.widgetWithText(AppButton, 'Criar turma');

  Future<void> submit(WidgetTester tester) async {
    await tester.ensureVisible(createButton());
    await tester.pumpAndSettle();
    await tester.tap(createButton());
    await tester.pumpAndSettle();
  }

  /// Types [date] (dd/mm/aaaa) in the picker's text entry and confirms.
  Future<void> typeDate(
    WidgetTester tester,
    String date, {
    String open = 'Escolher data',
  }) async {
    await tapText(tester, open);
    // With large text the picker is already a text entry.
    final toggle = find.byTooltip('Digitar a data');
    if (toggle.evaluate().isNotEmpty) {
      await tester.tap(toggle);
      await tester.pumpAndSettle();
    }
    await tester.enterText(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.byType(TextField),
      ),
      date,
    );
    await tapText(tester, 'OK');
  }

  Future<void> fill(WidgetTester tester, {String name = '2º B'}) async {
    await tester.enterText(find.byType(TextField), name);
    // Let the field scroll itself into view before going further down.
    await tester.pumpAndSettle();
    await typeDate(tester, '18/12/2027');
  }

  group('the way in', () {
    testWidgets('"Criar turma" is on an empty home', (tester) async {
      await openCreate(tester);
    });

    testWidgets('"Criar turma" is below the classes', (tester) async {
      gateway.list = [
        TeacherClass(
          id: '1',
          name: '1º A',
          code: ClassCode('XYZ789'),
          endsOn: DateTime(2027, 12, 18),
          moduleIds: const [],
        ),
      ];
      await openCreate(tester);
    });

    testWidgets('can go back without creating', (tester) async {
      await openCreate(tester);
      await tapText(tester, 'Voltar para suas turmas');

      expect(find.byType(TeacherHomeScreen), findsOneWidget);
      expect(find.byType(CreateClassScreen), findsNothing);
      expect(gateway.creations, isEmpty);
    });
  });

  group('the name', () {
    testWidgets('has a counter of 40, read in Portuguese', (tester) async {
      final handle = tester.ensureSemantics();
      await openCreate(tester);
      expect(find.text('0/40'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'a' * 45);
      await tester.pump();

      expect(find.text('40/40'), findsOneWidget);
      expect(find.bySemanticsLabel('40 de 40 caracteres'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('empty, is announced and focused first', (tester) async {
      final handle = tester.ensureSemantics();
      await openCreate(tester);
      await tester.enterText(find.byType(TextField), '   ');
      await submit(tester);

      expect(find.text(_noName), findsOneWidget);
      expect(find.text(_noDate), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
      expect(gateway.creations, isEmpty);
      handle.dispose();
    });

    testWidgets('is trimmed', (tester) async {
      await openCreate(tester);
      await fill(tester, name: '  2º B  ');
      await submit(tester);

      expect(gateway.creations.single.$1, '2º B');
    });
  });

  group('the end date', () {
    testWidgets('has no default and says what happens then', (tester) async {
      await openCreate(tester);

      expect(find.text('Escolher data'), findsOneWidget);
      expect(find.textContaining('Termina em'), findsNothing);
      expect(find.text(_deletion), findsOneWidget);
    });

    testWidgets('missing, is announced and focused', (tester) async {
      final handle = tester.ensureSemantics();
      await openCreate(tester);
      await tester.enterText(find.byType(TextField), '2º B');
      await submit(tester);

      expect(
        tester.getSemantics(find.text(_noDate)),
        isSemantics(label: _noDate, isLiveRegion: true),
      );
      expect(
        tester.getSemantics(find.text('Escolher data')),
        isSemantics(isButton: true, isFocused: true),
      );
      expect(gateway.creations, isEmpty);
      handle.dispose();
    });

    testWidgets('can be from tomorrow to 13 months from today', (tester) async {
      await openCreate(tester);
      await tapText(tester, 'Escolher data');

      final picker = tester.widget<DatePickerDialog>(
        find.byType(DatePickerDialog),
      );
      expect(picker.firstDate, DateTime(2026, 12, 26));
      expect(picker.lastDate, DateTime(2028, 1, 25));
      expect(picker.initialDate, isNull);
    });

    testWidgets('is typed as dd/mm/aaaa and shown so', (tester) async {
      await openCreate(tester);
      // Read as month/day, this would be refused or become May.
      await typeDate(tester, '05/02/2027');

      expect(find.byType(DatePickerDialog), findsNothing);
      expect(find.text('Termina em 05/02/2027'), findsOneWidget);
      expect(find.text('Mudar data'), findsOneWidget);
    });

    testWidgets('typed outside the limits or wrong, is refused', (
      tester,
    ) async {
      await openCreate(tester);
      await typeDate(tester, '26/01/2028');
      expect(find.text('Data fora do período.'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextField),
        ),
        '31/02/2027',
      );
      await tapText(tester, 'OK');
      expect(find.text('Use dd/mm/aaaa.'), findsOneWidget);
      expect(find.byType(DatePickerDialog), findsOneWidget);
    });

    testWidgets('the calendar is in Portuguese', (tester) async {
      await openCreate(tester);
      await tapText(tester, 'Escolher data');

      expect(find.text('Data de término'), findsWidgets);
      expect(find.text('dezembro de 2026'), findsOneWidget);
      expect(find.text('Cancelar'), findsOneWidget);
      await tapText(tester, 'Cancelar');
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(find.text('Escolher data'), findsOneWidget);
    });

    // The calendar cuts its two-digit days with large text.
    testWidgets('with large text, is typed instead', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await openCreate(tester, textScale: 2);
      await tapText(tester, 'Escolher data');

      expect(tester.takeException(), isNull);
      expect(find.byType(CalendarDatePicker), findsNothing);
      expect(find.byTooltip('Ver o calendário'), findsNothing);
      for (final (typed, message) in [
        ('31/02/2027', 'Use dd/mm/aaaa.'),
        ('26/01/2028', 'Data fora do período.'),
      ]) {
        await tester.enterText(
          find.descendant(
            of: find.byType(DatePickerDialog),
            matching: find.byType(TextField),
          ),
          typed,
        );
        await tapText(tester, 'OK');
        expect(
          tester
              .renderObject<RenderParagraph>(find.text(message))
              .didExceedMaxLines,
          isFalse,
          reason: message,
        );
      }
      await tester.enterText(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.byType(TextField),
        ),
        '18/12/2027',
      );
      await tapText(tester, 'OK');
      expect(find.text('Termina em 18/12/2027'), findsOneWidget);
    });
  });

  group('the modules', () {
    testWidgets('are optional, from the catalog of the device', (tester) async {
      await openCreate(tester);

      final boxes = tester.widgetList<CheckboxListTile>(
        find.byType(CheckboxListTile),
      );
      expect(boxes.map((box) => box.value), [false, false]);
      expect(find.text('Outro módulo'), findsOneWidget);
      expect(find.text(_later), findsNothing);

      await fill(tester);
      await submit(tester);
      expect(gateway.creations.single.$3, isEmpty);
    });

    testWidgets('chosen ones are sent in catalog order', (tester) async {
      await openCreate(tester);
      await fill(tester);
      final titles = tester
          .widgetList<CheckboxListTile>(find.byType(CheckboxListTile))
          .map((box) => (box.title! as Text).data!)
          .toList();
      await tapText(tester, titles[1]);
      await tapText(tester, titles[0]);
      await submit(tester);

      expect(gateway.creations.single.$3, ['example-module', 'other-module']);
    });

    testWidgets('without a catalog, can be chosen later', (tester) async {
      device = (await tester.runAsync(
        () => TestDevice.open(withCatalog: false),
      ))!;
      await openCreate(tester);

      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.text(_later), findsOneWidget);
    });
  });

  group('creating', () {
    testWidgets('shows the code, spelled for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await openCreate(tester);
      await fill(tester);
      await submit(tester);

      expect(gateway.creations.single.$2, DateTime(2027, 12, 18));
      expect(find.byType(ClassCodeScreen), findsOneWidget);
      expect(find.byType(CreateClassScreen), findsNothing);
      expect(
        tester.getSemantics(find.text('Turma criada')),
        isSemantics(isHeader: true),
      );
      expect(find.text('2º B'), findsOneWidget);
      expect(find.text('ABC-234'), findsOneWidget);
      expect(
        find.bySemanticsLabel('Código da turma: A, B, C, 2, 3, 4'),
        findsOneWidget,
      );
      expect(find.text(_dictate), findsOneWidget);
      handle.dispose();
    });

    testWidgets('goes back to the list with the new class', (tester) async {
      await openCreate(tester);
      await fill(tester);
      await submit(tester);
      await tapText(tester, 'Voltar para suas turmas');

      expect(find.byType(ClassCodeScreen), findsNothing);
      expect(find.text('2º B'), findsOneWidget);
      expect(find.text('Código: ABC-234'), findsOneWidget);
      expect(find.text('Você ainda não tem turmas.'), findsNothing);
    });

    testWidgets('happens once, however many taps', (tester) async {
      gateway.createGate = Completer<void>();
      await openCreate(tester);
      await fill(tester);
      await submit(tester);
      await submit(tester);

      expect(gateway.creations, hasLength(1));
      gateway.createGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ClassCodeScreen), findsOneWidget);
    });

    testWidgets('offline, says so and keeps what was typed', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.createFailure = Exception('offline');
      await openCreate(tester);
      await fill(tester);
      await submit(tester);

      expect(
        tester.getSemantics(find.text(_offline)),
        isSemantics(label: _offline, isLiveRegion: true),
      );
      expect(find.text('2º B'), findsOneWidget);
      expect(find.text('Termina em 18/12/2027'), findsOneWidget);

      gateway.createFailure = null;
      await submit(tester);
      expect(find.byType(ClassCodeScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('a refused name is shown on the name', (tester) async {
      gateway.createResult = const InvalidClassName();
      await openCreate(tester);
      await fill(tester);
      await submit(tester);

      expect(find.text(_refusedName), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).focusNode!.hasFocus,
        isTrue,
      );
    });

    testWidgets('a refused date is shown on the date', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.createResult = const InvalidEndDate();
      await openCreate(tester);
      await fill(tester);
      await submit(tester);

      expect(find.text(_refusedDate), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Mudar data')),
        isSemantics(isButton: true, isFocused: true),
      );
      handle.dispose();
    });
  });

  group('class dates', () {
    test('today is the day in São Paulo', () {
      expect(saoPauloDay(DateTime.utc(2027, 1, 31, 2)), DateTime(2027, 1, 30));
      expect(saoPauloDay(DateTime.utc(2027, 1, 31, 3)), DateTime(2027, 1, 31));
    });

    test('13 months later, as the database counts them', () {
      expect(lastEndDate(DateTime(2026, 12, 25)), DateTime(2028, 1, 25));
      // A day the month does not have becomes its last day.
      expect(lastEndDate(DateTime(2026, 1, 31)), DateTime(2027, 2, 28));
      expect(lastEndDate(DateTime(2027, 1, 30)), DateTime(2028, 2, 29));
    });
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('create screen, $name theme, text x$scale', (tester) async {
          tester.view
            ..physicalSize = const Size(360, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          await openCreate(tester, theme: theme, textScale: scale);
          await expectGuidelines(tester);
          await submit(tester);
          expect(tester.takeException(), isNull);
          await expectGuidelines(tester);
          await typeDate(tester, '18/12/2027', open: 'Escolher data');
          await expectGuidelines(tester);
          handle.dispose();
        });
      });
    }

    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('code screen at 320 dp, $name theme, text x$scale', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          // The widest characters of the code alphabet.
          final wide = TeacherClass(
            id: 'new',
            name: 'Turma da manhã do segundo ano',
            code: ClassCode('MWMWMW'),
            endsOn: DateTime(2027, 12, 18),
            moduleIds: const [],
          );
          gateway.createResult = ClassCreated(wide);
          await openCreate(tester, theme: theme, textScale: scale);
          await fill(tester);
          await submit(tester);
          expect(tester.takeException(), isNull);

          final code = find.text('MWM-WMW');
          // One line, inside the screen's padding, and no smaller than a
          // heading.
          final shown = tester.getRect(code);
          expect(shown.left, greaterThanOrEqualTo(SpaceTokens.lg));
          expect(shown.right, lessThanOrEqualTo(320 - SpaceTokens.lg));
          final laidOut = tester.getSize(code);
          expect(shown.height, greaterThanOrEqualTo(40));
          expect(
            shown.width / shown.height,
            moreOrLessEquals(laidOut.width / laidOut.height, epsilon: 0.01),
          );
          expect(laidOut.height, lessThan(2 * 57 * 1.5 * scale));

          await expectGuidelines(tester);
          await tester.ensureVisible(find.text('Voltar para suas turmas'));
          await tester.pumpAndSettle();
          await expectGuidelines(tester);
          handle.dispose();
        });
      });
    }
  });
}
