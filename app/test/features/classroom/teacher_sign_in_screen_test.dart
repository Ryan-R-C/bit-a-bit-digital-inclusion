import 'dart:async';

import 'package:app/features/classroom/data/teacher_gateway.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/classroom/presentation/teacher_home_screen.dart';
import 'package:app/features/classroom/presentation/teacher_sign_in_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';

const _link = 'Sou professor';
const _emailField = 'E-mail';
const _passwordField = 'Senha';
const _offline =
    'Não conseguimos conectar. Confira a internet e tente de novo.';

Future<void> _open(
  WidgetTester tester,
  FakeTeacherGateway gateway, {
  ThemeData? theme,
  double textScale = 1,
}) async {
  await pumpShell(tester, teacher: gateway, theme: theme, textScale: textScale);
  await tapText(tester, _link);
}

Future<void> _fill(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.widgetWithText(TextField, _emailField), email);
  await tester.enterText(
    find.widgetWithText(TextField, _passwordField),
    password,
  );
}

Future<void> _submit(WidgetTester tester) => tapText(tester, 'Entrar');

TextField _field(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(TextField, label));

void main() {
  late FakeTeacherGateway gateway;

  setUp(() => gateway = FakeTeacherGateway());

  group('link on the entry screen', () {
    testWidgets('is hidden without a configured project', (tester) async {
      await pumpShell(tester, teacher: null);

      expect(find.byType(EnterClassScreen), findsOneWidget);
      expect(find.text(_link), findsNothing);
    });

    testWidgets('is a button that opens the teacher sign-in', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpShell(tester, teacher: gateway);
      await tester.ensureVisible(find.text(_link));
      await tester.pumpAndSettle();

      expect(
        tester.getSemantics(find.widgetWithText(TextButton, _link)),
        isSemantics(label: _link, isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSize(find.widgetWithText(TextButton, _link)).height,
        greaterThanOrEqualTo(48),
      );
      await tapText(tester, _link);

      expect(find.byType(TeacherSignInScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('leads back to the student entry', (tester) async {
      await _open(tester, gateway);
      await tapText(tester, 'Voltar para a entrada do aluno');

      expect(find.byType(TeacherSignInScreen), findsNothing);
      expect(find.byType(EnterClassScreen), findsOneWidget);
    });
  });

  group('sign-in', () {
    testWidgets('has a heading and the fields for e-mail and password', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester, gateway);

      expect(
        tester.getSemantics(find.text('Entrar como professor')),
        isSemantics(isHeader: true),
      );
      final email = _field(tester, _emailField);
      expect(email.keyboardType, TextInputType.emailAddress);
      expect(email.autofillHints, contains(AutofillHints.email));
      expect(email.obscureText, isFalse);
      final password = _field(tester, _passwordField);
      expect(password.obscureText, isTrue);
      expect(password.autofillHints, contains(AutofillHints.password));
      handle.dispose();
    });

    testWidgets('signs in and opens the teacher home', (tester) async {
      await _open(tester, gateway);
      await _fill(tester, ' ana@escola.br ', ' segredo ');
      await _submit(tester);

      expect(gateway.signIns, [('ana@escola.br', ' segredo ')]);
      expect(find.byType(TeacherHomeScreen), findsOneWidget);
      expect(find.byType(TeacherSignInScreen), findsNothing);
      expect(find.byType(EnterClassScreen), findsNothing);
    });

    const invalid = {
      'an empty e-mail': (
        '',
        'x',
        _emailField,
        'Digite o e-mail da sua conta.',
      ),
      'an e-mail without @': (
        'ana',
        'x',
        _emailField,
        'Confira o e-mail: falta o @.',
      ),
      'an empty password': (
        'ana@escola.br',
        '',
        _passwordField,
        'Digite a sua senha.',
      ),
      'both fields empty': (
        '',
        '',
        _emailField,
        'Digite o e-mail da sua conta.',
      ),
    };
    invalid.forEach((name, form) {
      final (email, password, field, message) = form;
      testWidgets('$name is announced on the focused field', (tester) async {
        final handle = tester.ensureSemantics();
        await _open(tester, gateway);
        await _fill(tester, email, password);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump();
        await _submit(tester);

        expect(
          find.semantics.byLabel(field).evaluate().single,
          isSemantics(isFocused: true, hint: message),
        );
        expect(gateway.signIns, isEmpty);
        handle.dispose();
      });
    });

    const answers = <String, (TeacherSignInResult, String)>{
      'wrong e-mail or password': (
        WrongCredentials(),
        'E-mail ou senha incorretos. Confira e tente de novo.',
      ),
      'an account that is not a teacher': (
        NotATeacher(),
        'Essa conta não é de professor. Use a conta que recebeu o convite.',
      ),
    };
    answers.forEach((name, answer) {
      testWidgets('$name is announced', (tester) async {
        final handle = tester.ensureSemantics();
        gateway.result = answer.$1;
        await _open(tester, gateway);
        await _fill(tester, 'ana@escola.br', 'segredo');
        await _submit(tester);

        expect(
          tester.getSemantics(find.text(answer.$2)),
          isSemantics(label: answer.$2, isLiveRegion: true),
        );
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
        expect(find.byType(TeacherSignInScreen), findsOneWidget);
        handle.dispose();
      });
    });

    testWidgets('a connection failure asks to try again', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.signInFailure = Exception('offline');
      await _open(tester, gateway);
      await _fill(tester, 'ana@escola.br', 'segredo');
      await _submit(tester);

      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.text(_offline)),
        isSemantics(label: _offline, isLiveRegion: true),
      );

      gateway.signInFailure = null;
      await _submit(tester);
      expect(gateway.signIns, hasLength(2));
      expect(find.byType(TeacherHomeScreen), findsOneWidget);
      handle.dispose();
    });

    testWidgets('cannot be left or sent twice while it runs', (tester) async {
      final gate = Completer<void>();
      gateway.signInGate = gate;
      await _open(tester, gateway);
      await _fill(tester, 'ana@escola.br', 'segredo');
      await tester.ensureVisible(find.text('Entrar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Entrar'));
      await tester.pump();

      expect(_field(tester, _emailField).enabled, isFalse);
      expect(
        tester
            .widget<AppButton>(find.widgetWithText(AppButton, 'Entrar'))
            .onPressed,
        isNull,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byType(TeacherSignInScreen), findsOneWidget);

      gate.complete();
      await tester.pumpAndSettle();
      expect(gateway.signIns, hasLength(1));
      expect(find.byType(TeacherHomeScreen), findsOneWidget);
    });

    testWidgets('does not sign in while a student is on the device', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final store = MemoryStudentStore()
        ..saved = Student(nickname: Nickname('Lua'), classroomId: 'c1');
      await pumpShell(
        tester,
        teacher: gateway,
        store: store,
        home: const TeacherSignInScreen(),
      );

      expect(
        find.text(
          'Este aparelho está sendo usado por um aluno. Para o aluno não '
          'perder o acesso à turma, entre como professor no seu próprio '
          'aparelho.',
        ),
        findsOneWidget,
      );
      expect(find.byType(TextField), findsNothing);
      expect(find.text('Entrar'), findsNothing);
      expect(gateway.signIns, isEmpty);
      await expectGuidelines(tester);
      handle.dispose();
    });
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('guidelines, $name theme, text x$scale', (tester) async {
          tester.view
            ..physicalSize = const Size(360, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          gateway.result = const WrongCredentials();
          await _open(tester, gateway, theme: theme, textScale: scale);
          await expectGuidelines(tester);
          // Show the errors too: they are part of the screen.
          await _submit(tester);
          await expectGuidelines(tester);
          await _fill(tester, 'ana@escola.br', 'segredo');
          await _submit(tester);
          await expectGuidelines(tester);
          expect(tester.takeException(), isNull);
          handle.dispose();
        });
      });
    }
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('entry screen with the link, $name, x$scale', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(360, 800)
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final handle = tester.ensureSemantics();
          await pumpShell(
            tester,
            teacher: gateway,
            theme: theme,
            textScale: scale,
          );
          await tester.ensureVisible(find.text(_link));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          await expectGuidelines(tester);
          handle.dispose();
        });
      });
    }
  });
}
