import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/classroom/presentation/teacher_home_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';

const _offline =
    'Não conseguimos conectar. Confira a internet e tente de novo.';

TeacherClass _class(String id, String name, String code, DateTime endsOn) =>
    TeacherClass(
      id: id,
      name: name,
      code: ClassCode(code),
      endsOn: endsOn,
      moduleIds: const [],
    );

void main() {
  late FakeTeacherGateway gateway;

  setUp(() {
    gateway = FakeTeacherGateway()
      ..hasTeacherSession = true
      ..list = [
        _class('1', '1º A', 'ABC234', DateTime(2027, 12, 18)),
        _class(
          '2',
          'Turma da manhã do segundo ano',
          'XYZ789',
          DateTime(2027, 2, 5),
        ),
      ];
  });

  testWidgets('the app starts on the teacher home, with no student tabs', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpShell(tester, teacher: gateway);

    expect(find.byType(TeacherHomeScreen), findsOneWidget);
    expect(find.byType(EnterClassScreen), findsNothing);
    expect(find.byType(AppNavigationBar), findsNothing);
    expect(
      tester.getSemantics(find.text('Suas turmas')),
      isSemantics(isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('lists the classes with code and end date', (tester) async {
    await pumpShell(tester, teacher: gateway);

    expect(find.text('1º A'), findsOneWidget);
    expect(find.text('Código: ABC-234'), findsOneWidget);
    expect(find.text('Termina em 18/12/2027'), findsOneWidget);
    expect(find.text('Turma da manhã do segundo ano'), findsOneWidget);
    expect(find.text('Código: XYZ-789'), findsOneWidget);
    expect(find.text('Termina em 05/02/2027'), findsOneWidget);
    expect(find.text('Você ainda não tem turmas.'), findsNothing);
  });

  testWidgets('says when there are no classes', (tester) async {
    gateway.list = [];
    await pumpShell(tester, teacher: gateway);

    expect(find.text('Você ainda não tem turmas.'), findsOneWidget);
  });

  testWidgets('offline, keeps the home and can try again', (tester) async {
    final handle = tester.ensureSemantics();
    gateway.classesFailure = Exception('offline');
    await pumpShell(tester, teacher: gateway);

    expect(find.byType(TeacherHomeScreen), findsOneWidget);
    expect(
      tester.getSemantics(find.text(_offline)),
      isSemantics(label: _offline, isLiveRegion: true),
    );
    expect(find.text('1º A'), findsNothing);
    expect(gateway.signOuts, 0);

    gateway.classesFailure = null;
    await tapText(tester, 'Tentar de novo');
    expect(find.text('1º A'), findsOneWidget);
    expect(find.text(_offline), findsNothing);
    handle.dispose();
  });

  testWidgets('a stored account that is not a teacher is signed out', (
    tester,
  ) async {
    gateway.teacher = false;
    await pumpShell(tester, teacher: gateway);

    expect(gateway.signOuts, 1);
    expect(find.byType(TeacherHomeScreen), findsNothing);
    expect(find.byType(EnterClassScreen), findsOneWidget);
  });

  testWidgets('"Sair" signs out and goes back to the student entry', (
    tester,
  ) async {
    await pumpShell(tester, teacher: gateway);
    await tapText(tester, 'Sair');

    expect(gateway.signOuts, 1);
    expect(find.byType(TeacherHomeScreen), findsNothing);
    expect(find.byType(EnterClassScreen), findsOneWidget);
  });

  testWidgets('a student on the device keeps the student screens', (
    tester,
  ) async {
    final store = MemoryStudentStore()
      ..saved = Student(nickname: Nickname('Lua'), classroomId: 'c1');
    await pumpShell(tester, teacher: gateway, store: store);

    expect(find.byType(AppNavigationBar), findsOneWidget);
    expect(find.byType(TeacherHomeScreen), findsNothing);
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};
    final states = <String, void Function(FakeTeacherGateway)>{
      'classes': (_) {},
      'empty': (gateway) => gateway.list = [],
      'offline': (gateway) => gateway.classesFailure = Exception('offline'),
    };
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        states.forEach((state, arrange) {
          testWidgets('$state, $name theme, text x$scale', (tester) async {
            tester.view
              ..physicalSize = const Size(360, 800)
              ..devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final handle = tester.ensureSemantics();
            arrange(gateway);
            await pumpShell(
              tester,
              teacher: gateway,
              theme: theme,
              textScale: scale,
            );
            expect(tester.takeException(), isNull);
            await expectGuidelines(tester);
            await tester.ensureVisible(find.text('Sair'));
            await tester.pumpAndSettle();
            await expectGuidelines(tester);
            handle.dispose();
          });
        });
      });
    }
  });
}
