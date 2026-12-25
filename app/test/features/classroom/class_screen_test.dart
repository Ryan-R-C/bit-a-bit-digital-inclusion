import 'dart:async';

import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/class_screen.dart';
import 'package:app/features/classroom/presentation/teacher_home_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';

const _offline =
    'Não conseguimos conectar. Confira a internet e tente de novo.';
const _teacherOnly = 'Esta tela é só sua. Não projete para a turma.';
const _empty =
    'Nenhum aluno entrou ainda. Dite ou escreva no quadro o código da turma.';
const _removal =
    'O progresso de Lua nesta turma será apagado. Isso não pode ser desfeito.';
const _allowed =
    'Troca liberada. Até 14:05, Lua pode entrar no novo aparelho com o mesmo '
    'apelido.';

StudentSummary _student(String id, String nickname, int completed) =>
    StudentSummary(id: id, nickname: nickname, completedLessons: completed);

void main() {
  late FakeTeacherGateway gateway;

  setUp(() {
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
          _student('s1', 'Ana', 0),
          _student('s2', 'Lua', 1),
          _student('s3', 'Zeca', 3),
        ],
      };
  });

  Future<void> open(
    WidgetTester tester, {
    ThemeData? theme,
    double textScale = 1,
    bool settle = true,
  }) async {
    await pumpShell(
      tester,
      teacher: gateway,
      theme: theme,
      textScale: textScale,
    );
    await tester.ensureVisible(find.text('1º A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1º A'));
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }
  }

  Future<void> tapOptions(WidgetTester tester, String nickname) async {
    final button = find.byTooltip('Opções de $nickname');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('a class card on the home is a button that opens the class', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpShell(tester, teacher: gateway);
    expect(
      tester.getSemantics(find.text('1º A')),
      isSemantics(isButton: true, hasTapAction: true),
    );

    await tapText(tester, '1º A');

    expect(find.byType(ClassScreen), findsOneWidget);
    handle.dispose();
  });

  testWidgets('shows name, code, end date and that it is only the teacher\'s', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);

    expect(
      tester.getSemantics(find.text('1º A')),
      isSemantics(label: '1º A', isHeader: true),
    );
    expect(find.text('Código: ABC-234'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Código da turma: A, B, C, 2, 3, 4'),
      findsOneWidget,
    );
    expect(find.text('Termina em 18/12/2027'), findsOneWidget);
    expect(find.text(_teacherOnly), findsOneWidget);
    expect(
      tester.getSemantics(find.text('Alunos')),
      isSemantics(isHeader: true),
    );

    await tapText(tester, 'Voltar para suas turmas');
    expect(find.byType(TeacherHomeScreen), findsOneWidget);
    expect(find.byType(ClassScreen), findsNothing);
    handle.dispose();
  });

  testWidgets('lists students with how many lessons each completed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);

    for (final (nickname, count) in [
      ('Ana', 'Nenhuma lição concluída'),
      ('Lua', '1 lição concluída'),
      ('Zeca', '3 lições concluídas'),
    ]) {
      expect(find.text(count), findsOneWidget);
      // One stop for the student, and a button of its own for the options.
      expect(
        tester.getSemantics(find.text(nickname)),
        isSemantics(label: '$nickname\n$count'),
      );
      expect(
        tester.getSemantics(find.byTooltip('Opções de $nickname')),
        isSemantics(
          tooltip: 'Opções de $nickname',
          isButton: true,
          hasTapAction: true,
        ),
      );
    }
    expect(find.text(_empty), findsNothing);
    handle.dispose();
  });

  testWidgets('says how students enter when none has yet', (tester) async {
    gateway.studentsByClass = {};
    await open(tester);

    expect(find.text(_empty), findsOneWidget);
  });

  testWidgets('shows it is loading', (tester) async {
    gateway.studentsGate = Completer<void>();
    await open(tester, settle: false);

    expect(find.bySemanticsLabel('Carregando'), findsOneWidget);
    expect(find.text(_empty), findsNothing);

    gateway.studentsGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Lua'), findsOneWidget);
  });

  testWidgets('offline, keeps the class and can try again', (tester) async {
    final handle = tester.ensureSemantics();
    gateway.studentsFailure = Exception('offline');
    await open(tester);

    expect(
      tester.getSemantics(find.text(_offline)),
      isSemantics(label: _offline, isLiveRegion: true),
    );
    expect(find.text('Código: ABC-234'), findsOneWidget);
    expect(find.text(_empty), findsNothing);

    gateway.studentsFailure = null;
    await tapText(tester, 'Tentar de novo');
    expect(find.text('Lua'), findsOneWidget);
    expect(find.text(_offline), findsNothing);
    handle.dispose();
  });

  testWidgets('allows a device change and says until what time', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Liberar troca de aparelho');

    expect(gateway.deviceChanges, ['s2']);
    expect(gateway.removals, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester.getSemantics(find.text(_allowed)),
      isSemantics(label: _allowed, isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('a device change that fails says so', (tester) async {
    await open(tester);
    gateway.actionFailure = Exception('offline');
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Liberar troca de aparelho');

    expect(find.text(_offline), findsOneWidget);
    expect(find.text(_allowed), findsNothing);
    expect(find.text('Lua'), findsOneWidget);

    gateway.actionFailure = null;
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Liberar troca de aparelho');
    expect(find.text(_offline), findsNothing);
    expect(find.text(_allowed), findsOneWidget);
  });

  testWidgets('closing the options changes nothing', (tester) async {
    await open(tester);
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Fechar');

    expect(find.byType(AlertDialog), findsNothing);
    expect(gateway.deviceChanges, isEmpty);
    expect(gateway.removals, isEmpty);
  });

  testWidgets('removing says what is lost and can be cancelled', (
    tester,
  ) async {
    await open(tester);
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Remover da turma');

    expect(find.text('Remover Lua da turma?'), findsOneWidget);
    expect(find.text(_removal), findsOneWidget);
    expect(gateway.removals, isEmpty);

    await tapText(tester, 'Cancelar');
    expect(gateway.removals, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Lua'), findsOneWidget);
  });

  testWidgets('confirming removes, refreshes the list and says so', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Remover da turma');
    await tapText(tester, 'Remover');

    expect(gateway.removals, ['s2']);
    expect(find.text('Lua'), findsNothing);
    expect(find.text('Ana'), findsOneWidget);
    const removed = 'Lua não está mais na turma.';
    expect(
      tester.getSemantics(find.text(removed)),
      isSemantics(label: removed, isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('a removal that fails keeps the student and says so', (
    tester,
  ) async {
    await open(tester);
    gateway.actionFailure = Exception('offline');
    await tapOptions(tester, 'Lua');
    await tapText(tester, 'Remover da turma');
    await tapText(tester, 'Remover');

    expect(find.text(_offline), findsOneWidget);
    expect(find.text('Lua'), findsOneWidget);
    expect(find.text('Lua não está mais na turma.'), findsNothing);
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};

    void smallPhone(WidgetTester tester) {
      tester.view
        ..physicalSize = const Size(320, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }

    Future<void> check(WidgetTester tester) async {
      expect(tester.takeException(), isNull);
      await expectGuidelines(tester);
    }

    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('list, options and removal, $name, text x$scale', (
          tester,
        ) async {
          smallPhone(tester);
          final handle = tester.ensureSemantics();
          gateway.studentsByClass = {
            'c1': [_student('s2', 'Maria Eduarda Santos', 12)],
          };
          await open(tester, theme: theme, textScale: scale);
          await check(tester);

          await tapOptions(tester, 'Maria Eduarda Santos');
          await check(tester);
          await tapText(tester, 'Remover da turma');
          await check(tester);
          await tapText(tester, 'Remover');
          await check(tester);
          await tester.ensureVisible(find.text('Voltar para suas turmas'));
          await tester.pumpAndSettle();
          await check(tester);
          handle.dispose();
        });

        testWidgets('empty and not loaded, $name, text x$scale', (
          tester,
        ) async {
          smallPhone(tester);
          final handle = tester.ensureSemantics();
          gateway.studentsFailure = Exception('offline');
          await open(tester, theme: theme, textScale: scale);
          await check(tester);

          gateway
            ..studentsFailure = null
            ..studentsByClass = {};
          await tapText(tester, 'Tentar de novo');
          await check(tester);
          handle.dispose();
        });

        testWidgets('allowed and offline, $name, text x$scale', (tester) async {
          smallPhone(tester);
          final handle = tester.ensureSemantics();
          await open(tester, theme: theme, textScale: scale);
          await tapOptions(tester, 'Lua');
          await tapText(tester, 'Liberar troca de aparelho');
          await check(tester);

          gateway.actionFailure = Exception('offline');
          await tapOptions(tester, 'Lua');
          await tapText(tester, 'Liberar troca de aparelho');
          await check(tester);
          handle.dispose();
        });
      });
    }
  });
}
