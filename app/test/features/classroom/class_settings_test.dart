import 'dart:async';

import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/class_modules_screen.dart';
import 'package:app/features/classroom/presentation/class_screen.dart';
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
const _later = 'Você pode escolher os módulos depois.';
const _none = 'Nenhum módulo escolhido ainda.';
const _saved = 'Módulos salvos.';
const _title = 'Apagar a turma 1º A?';
const _lost =
    'Os apelidos, o progresso e as sessões dos alunos desta turma serão '
    'apagados. Isso não pode ser desfeito.';
const _deleted = 'A turma 1º A foi apagada.';
const _example = 'Módulo de exemplo';
const _other = 'Outro módulo';

TeacherClass _class(String id, String name, List<String> modules) =>
    TeacherClass(
      id: id,
      name: name,
      code: ClassCode('ABC234'),
      endsOn: DateTime(2027, 1, 1),
      moduleIds: modules,
    );

void main() {
  late FakeTeacherGateway gateway;
  late TestDevice device;

  setUp(() async {
    gateway = FakeTeacherGateway()
      ..hasTeacherSession = true
      ..list = [
        _class('c1', '1º A', ['other-module', 'gone-module']),
      ]
      ..studentsByClass = {
        'c1': [
          const StudentSummary(id: 's1', nickname: 'Lua', completedLessons: 2),
        ],
      };
    device = await TestDevice.open(extraModule: true);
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
    ],
  );

  Future<void> openClass(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
  }) async {
    await pumpHome(tester, theme: theme, textScale: textScale);
    await tapText(tester, '1º A');
    expect(find.byType(ClassScreen), findsOneWidget);
  }

  Future<void> openEditor(WidgetTester tester) async {
    await openClass(tester);
    await tapText(tester, 'Mudar módulos');
    expect(find.byType(ClassModulesScreen), findsOneWidget);
  }

  /// Each checkbox's title and whether it is checked, in order.
  List<(String, bool)> boxes(WidgetTester tester) => [
    for (final box in tester.widgetList<CheckboxListTile>(
      find.byType(CheckboxListTile),
    ))
      ((box.title! as Text).data!, box.value!),
  ];

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  Future<void> askToDelete(WidgetTester tester) async {
    await tapText(tester, 'Apagar turma');
    expect(find.byType(AlertDialog), findsOneWidget);
  }

  Future<void> confirmDelete(WidgetTester tester) async {
    await askToDelete(tester);
    await tapText(tester, 'Apagar');
  }

  void expectAnnounced(WidgetTester tester, String message) => expect(
    tester.getSemantics(find.text(message)),
    isSemantics(label: message, isLiveRegion: true),
  );

  group('the modules of a class', () {
    testWidgets('are listed by title, or by id if not in the catalog', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await openClass(tester);

      expect(
        tester.getSemantics(find.text('Módulos da turma')),
        isSemantics(isHeader: true),
      );
      expect(find.text(_other), findsOneWidget);
      expect(find.text('gone-module'), findsOneWidget);
      expect(find.text(_example), findsNothing);
      expect(find.text(_none), findsNothing);
      handle.dispose();
    });

    testWidgets('says when none is chosen', (tester) async {
      gateway.list = [_class('c1', '1º A', const [])];
      await openClass(tester);

      expect(find.text(_none), findsOneWidget);
    });

    testWidgets('are changed with the chosen ones checked', (tester) async {
      final handle = tester.ensureSemantics();
      await openEditor(tester);

      expect(
        tester.getSemantics(find.text('Mudar módulos')),
        isSemantics(isHeader: true),
      );
      expect(boxes(tester), [
        (_example, false),
        (_other, true),
        ('gone-module', true),
      ]);
      handle.dispose();
    });

    testWidgets('are saved, shown and announced', (tester) async {
      final handle = tester.ensureSemantics();
      await openEditor(tester);
      await tapText(tester, _example);
      await tapText(tester, 'Salvar');

      expect(gateway.moduleUpdates.single.$1, 'c1');
      expect(gateway.moduleUpdates.single.$2, [
        'example-module',
        'other-module',
        'gone-module',
      ]);
      expect(find.byType(ClassModulesScreen), findsNothing);
      expect(find.text(_example), findsOneWidget);
      expectAnnounced(tester, _saved);

      // The home has the new class too.
      await goBack(tester);
      await tapText(tester, '1º A');
      expect(find.text(_example), findsOneWidget);
      expect(find.text(_saved), findsNothing);
      handle.dispose();
    });

    testWidgets('can all be taken out', (tester) async {
      await openEditor(tester);
      await tapText(tester, _other);
      await tapText(tester, 'gone-module');
      await tapText(tester, 'Salvar');

      expect(gateway.moduleUpdates.single.$2, isEmpty);
      expect(find.text(_none), findsOneWidget);
    });

    testWidgets('leaving without saving changes nothing', (tester) async {
      await openEditor(tester);
      await tapText(tester, _example);
      await tapText(tester, 'Voltar sem salvar');

      expect(gateway.moduleUpdates, isEmpty);
      expect(find.text(_example), findsNothing);
      expect(find.text(_saved), findsNothing);
    });

    testWidgets('a failed save keeps the choices and says so', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.actionFailure = Exception('offline');
      await openEditor(tester);
      await tapText(tester, _example);
      await tapText(tester, 'Salvar');

      expect(find.byType(ClassModulesScreen), findsOneWidget);
      expectAnnounced(tester, _offline);
      expect(boxes(tester).first, (_example, true));

      gateway.actionFailure = null;
      await tapText(tester, 'Salvar');
      expectAnnounced(tester, _saved);
      expect(find.text(_offline), findsNothing);
      handle.dispose();
    });

    testWidgets('are saved once, without leaving meanwhile', (tester) async {
      gateway.actionGate = Completer<void>();
      await openEditor(tester);
      await tapText(tester, 'Salvar');

      await tapText(tester, 'Salvar');
      await goBack(tester);
      expect(find.byType(ClassModulesScreen), findsOneWidget);
      expect(gateway.moduleUpdates, hasLength(1));

      gateway.actionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ClassModulesScreen), findsNothing);
    });

    testWidgets('without a catalog, can be chosen later', (tester) async {
      device = (await tester.runAsync(
        () => TestDevice.open(withCatalog: false),
      ))!;
      await openEditor(tester);

      expect(find.text(_later), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.text('Salvar'), findsNothing);
      await tapText(tester, 'Voltar sem salvar');
      expect(find.text('other-module'), findsOneWidget);
    });
  });

  group('deleting a class', () {
    testWidgets('is the last action of the screen', (tester) async {
      await openClass(tester);

      expect(
        tester.getTopLeft(find.text('Apagar turma')).dy,
        greaterThan(
          tester.getBottomLeft(find.text('Voltar para suas turmas')).dy,
        ),
      );
    });

    testWidgets('says what is lost and can be cancelled', (tester) async {
      await openClass(tester);
      await askToDelete(tester);

      expect(find.text(_title), findsOneWidget);
      expect(find.text(_lost), findsOneWidget);
      expect(gateway.deletions, isEmpty);

      await tapText(tester, 'Cancelar');
      expect(gateway.deletions, isEmpty);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(ClassScreen), findsOneWidget);
    });

    testWidgets('returns to the refreshed home and says so', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.list = [...gateway.list, _class('c2', '2º B', const [])];
      await openClass(tester);
      await confirmDelete(tester);

      expect(gateway.deletions, ['c1']);
      expect(find.byType(TeacherHomeScreen), findsOneWidget);
      expect(find.byType(ClassScreen), findsNothing);
      expect(find.text('1º A'), findsNothing);
      expect(find.text('2º B'), findsOneWidget);
      expectAnnounced(tester, _deleted);

      // The message is gone once the teacher moves on.
      await tapText(tester, '2º B');
      await goBack(tester);
      expect(find.text(_deleted), findsNothing);
      handle.dispose();
    });

    testWidgets('that fails keeps the class and says so', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.actionFailure = Exception('offline');
      await openClass(tester);
      await confirmDelete(tester);

      expect(find.byType(ClassScreen), findsOneWidget);
      expectAnnounced(tester, _offline);

      await goBack(tester);
      expect(find.text('1º A'), findsOneWidget);
      expect(find.text(_deleted), findsNothing);
      handle.dispose();
    });

    testWidgets('happens once, without leaving meanwhile', (tester) async {
      gateway.actionGate = Completer<void>();
      await openClass(tester);
      await confirmDelete(tester);

      await goBack(tester);
      expect(find.byType(ClassScreen), findsOneWidget);
      await tapText(tester, 'Apagar turma');
      expect(find.byType(AlertDialog), findsNothing);
      expect(gateway.deletions, ['c1']);

      gateway.actionGate!.complete();
      await tester.pumpAndSettle();
      expect(find.byType(ClassScreen), findsNothing);
    });
  });

  group('the warning before a class is deleted', () {
    for (final (days, text) in [
      for (var days = 7; days >= 2; days--)
        (days, 'Será apagada em $days dias'),
      (1, 'Será apagada amanhã'),
      (0, 'Será apagada hoje'),
    ]) {
      testWidgets('with $days days left, is on the home and in the class', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        gateway
          ..list = [...gateway.list, _class('c2', '2º B', const [])]
          ..warnings = {'c1': days};
        await pumpHome(tester);

        expect(find.text(text), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
        // Read with the card of its class.
        expect(tester.getSemantics(find.text('1º A')).label, contains(text));
        expect(
          tester.getSemantics(find.text('1º A')),
          isSemantics(isButton: true),
        );

        await tapText(tester, '1º A');
        expect(find.text(text), findsOneWidget);
        expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
        expect(
          tester.getTopLeft(find.text(text)).dy,
          lessThan(tester.getTopLeft(find.text('Módulos da turma')).dy),
        );
        handle.dispose();
      });
    }

    testWidgets('is not shown for the other classes', (tester) async {
      await openClass(tester);

      expect(find.textContaining('Será apagada'), findsNothing);
      expect(find.byIcon(Icons.warning_amber_outlined), findsNothing);
    });

    testWidgets('that cannot be loaded does not hide the classes', (
      tester,
    ) async {
      gateway.warningsFailure = Exception('offline');
      await pumpHome(tester);

      expect(find.text('1º A'), findsOneWidget);
      expect(find.text(_offline), findsNothing);
      expect(find.textContaining('Será apagada'), findsNothing);

      await tapText(tester, '1º A');
      expect(find.text('Lua'), findsOneWidget);
      expect(find.textContaining('Será apagada'), findsNothing);
    });

    testWidgets('is read again when the list is retried', (tester) async {
      gateway
        ..classesFailure = Exception('offline')
        ..warningsFailure = Exception('offline');
      await pumpHome(tester);

      gateway
        ..classesFailure = null
        ..warningsFailure = null
        ..warnings = {'c1': 3};
      await tapText(tester, 'Tentar de novo');
      expect(find.text('Será apagada em 3 dias'), findsOneWidget);
    });
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

    Future<void> check(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      for (final paragraph in tester.renderObjectList<RenderParagraph>(
        find.byType(RichText),
      )) {
        expect(
          paragraph.didExceedMaxLines,
          isFalse,
          reason: paragraph.text.toPlainText(),
        );
      }
      await expectGuidelines(tester);
    }

    Future<void> scrollTo(WidgetTester tester, String text) async {
      await tester.ensureVisible(find.text(text));
      await tester.pumpAndSettle();
      await check(tester);
    }

    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('class settings at 320 dp, $name, text x$scale', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          gateway.warnings = {'c1': 7};
          await pumpHome(tester, theme: theme, textScale: scale);
          await scrollTo(tester, 'Será apagada em 7 dias');

          await tapText(tester, '1º A');
          await check(tester);
          await scrollTo(tester, 'Mudar módulos');
          await scrollTo(tester, 'Apagar turma');

          await tapText(tester, 'Mudar módulos');
          await check(tester);
          await scrollTo(tester, 'gone-module');
          gateway.actionFailure = Exception('offline');
          await tapText(tester, 'Salvar');
          await scrollTo(tester, _offline);
          gateway.actionFailure = null;
          await tapText(tester, 'Salvar');
          await check(tester);

          await askToDelete(tester);
          await check(tester);
          await tapText(tester, 'Apagar');
          await check(tester);
          expect(find.text(_deleted), findsOneWidget);
          handle.dispose();
        });
      });
    }
  });
}
