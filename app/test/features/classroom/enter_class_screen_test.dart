import 'dart:async';

import 'package:app/features/classroom/data/classroom_gateway.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/classroom/presentation/session.dart';
import 'package:app/shell/app_shell.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast_memory.dart';

import '../../support/empty_device.dart';

final class _MemoryStudentStore implements StudentStore {
  Student? saved;

  @override
  Future<Student?> load() async => saved;

  @override
  Future<void> save(Student student) async => saved = student;

  @override
  Future<void> clear() async => saved = null;

  @override
  Future<Student?> previous() async => null;

  @override
  Future<void> setPrevious(Student? student) async {}
}

final class _FakeGateway implements ClassroomGateway {
  _FakeGateway(this.result);

  JoinResult? result;
  Exception? failure;
  final calls = <(ClassCode, Nickname)>[];

  @override
  Future<JoinResult> join(ClassCode code, Nickname nickname) async {
    calls.add((code, nickname));
    if (failure case final failure?) throw failure;
    return result ?? Joined(Student(nickname: nickname, classroomId: 'c1'));
  }

  @override
  Future<void> leave() async {}
}

const _codeField = 'Código da turma';
const _nicknameField = 'Seu apelido';

Future<void> _pump(
  WidgetTester tester, {
  required _FakeGateway gateway,
  required _MemoryStudentStore store,
  ThemeData? theme,
  double textScale = 1,
  Widget home = const EnterClassScreen(),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        classroomGatewayProvider.overrideWithValue(gateway),
        studentStoreProvider.overrideWith((ref) async => store),
        ...emptyDeviceOverrides(),
      ],
      child: MaterialApp(
        theme: theme ?? AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String code, String nickname) async {
  await tester.enterText(find.widgetWithText(TextField, _codeField), code);
  await tester.enterText(
    find.widgetWithText(TextField, _nicknameField),
    nickname,
  );
}

Future<void> _enter(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Entrar'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  late _FakeGateway gateway;
  late _MemoryStudentStore store;

  setUp(() {
    gateway = _FakeGateway(null);
    store = _MemoryStudentStore();
  });

  group('class code', () {
    for (final typed in ['ABC-234', 'ABC234', 'abc-234', 'abc234', 'abc 234']) {
      testWidgets('accepts "$typed"', (tester) async {
        await _pump(tester, gateway: gateway, store: store);
        await _fill(tester, typed, 'Lua');
        await _enter(tester);

        expect(gateway.calls.single.$1, ClassCode('ABC-234'));
        expect(gateway.calls.single.$2, Nickname('Lua'));
      });
    }

    testWidgets('refuses an invalid code without calling the gateway', (
      tester,
    ) async {
      await _pump(tester, gateway: gateway, store: store);
      await _fill(tester, 'ABC-OIL', 'Lua');
      await _enter(tester);

      expect(find.textContaining('O código tem 6 letras'), findsOneWidget);
      expect(gateway.calls, isEmpty);
    });

    testWidgets('moves focus to the code field, so its error is read', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, gateway: gateway, store: store);
      await _fill(tester, 'ABC-OIL', 'x');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await _enter(tester);

      expect(
        find.semantics.byLabel(_codeField).evaluate().single,
        isSemantics(
          isFocused: true,
          hint: 'O código tem 6 letras e números, como ABC-234.',
        ),
      );
      handle.dispose();
    });

    testWidgets('has a limit of 7 characters and the right keyboard config', (
      tester,
    ) async {
      await _pump(tester, gateway: gateway, store: store);
      final field = tester.widget<TextField>(
        find.widgetWithText(TextField, _codeField),
      );
      expect(field.maxLength, 7);
      expect(field.textCapitalization, TextCapitalization.characters);
      expect(field.keyboardType, TextInputType.text);
    });
  });

  group('nickname', () {
    testWidgets('with a valid code, moves focus to the nickname error', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, gateway: gateway, store: store);
      await _fill(tester, 'ABC-234', 'x');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump();
      await _enter(tester);

      expect(
        find.semantics.byLabel(_nicknameField).evaluate().single,
        isSemantics(
          isFocused: true,
          hint: 'O apelido precisa ter pelo menos 2 caracteres.',
        ),
      );
      expect(gateway.calls, isEmpty);
      handle.dispose();
    });

    const cases = {
      'L': 'pelo menos 2 caracteres',
      'Abcdefghijklmnopqrstu': 'no máximo 20 caracteres',
      ' Lua': 'espaços do começo e do fim',
      'Lua!': 'só letras, números e espaço',
    };
    cases.forEach((nickname, message) {
      testWidgets('refuses "$nickname"', (tester) async {
        await _pump(tester, gateway: gateway, store: store);
        await _fill(tester, 'ABC-234', nickname);
        await _enter(tester);

        expect(find.textContaining(message), findsOneWidget);
        expect(gateway.calls, isEmpty);
      });
    });

    testWidgets('tells the student not to use the full name', (tester) async {
      await _pump(tester, gateway: gateway, store: store);
      expect(find.textContaining('Não use seu nome completo'), findsOneWidget);
    });

    testWidgets('accepts accents typed as letter plus combining mark', (
      tester,
    ) async {
      await _pump(tester, gateway: gateway, store: store);
      await _fill(tester, 'ABC-234', 'Jose\u0301 Ma\u0303e');
      await _enter(tester);

      expect(gateway.calls.single.$2.value, 'José Mãe');
    });
  });

  group('gateway answers', () {
    final answers = <String, (JoinResult, String)>{
      'class not found': (const ClassNotFound(), 'Não achamos uma turma'),
      'nickname taken': (const NicknameTaken(), 'peça ao professor'),
      'too many attempts': (const TooManyAttempts(), 'Muitas tentativas'),
    };
    answers.forEach((name, answer) {
      testWidgets(name, (tester) async {
        gateway.result = answer.$1;
        await _pump(tester, gateway: gateway, store: store);
        await _fill(tester, 'ABC-234', 'Lua');
        await _enter(tester);

        expect(find.textContaining(answer.$2), findsOneWidget);
        expect(store.saved, isNull);
        expect(find.byIcon(Icons.error_outline), findsOneWidget);
      });
    });

    testWidgets('a connection failure asks to try again', (tester) async {
      final handle = tester.ensureSemantics();
      gateway.failure = Exception('offline');
      await _pump(tester, gateway: gateway, store: store);
      await _fill(tester, 'ABC-234', 'Lua');
      await _enter(tester);

      const message =
          'Não conseguimos conectar. Confira a internet e tente de novo.';
      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(find.text(message)),
        isSemantics(label: message, isLiveRegion: true),
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(store.saved, isNull);

      // The student can try again, and the message goes away.
      gateway.failure = null;
      await _enter(tester);
      expect(gateway.calls, hasLength(2));
      expect(find.text(message), findsNothing);
      expect(store.saved, isNotNull);
      handle.dispose();
    });

    testWidgets('joined saves the student and opens the shell', (tester) async {
      await _pump(
        tester,
        gateway: gateway,
        store: store,
        home: const AppShell(),
      );
      expect(find.byType(EnterClassScreen), findsOneWidget);
      await _fill(tester, 'abc234', 'Lua');
      await _enter(tester);

      expect(store.saved?.nickname, Nickname('Lua'));
      expect(find.byType(EnterClassScreen), findsNothing);
      expect(find.byType(AppNavigationBar), findsOneWidget);
    });
  });

  group('saved session', () {
    testWidgets('the student stays in the class when the app reopens', (
      tester,
    ) async {
      store.saved = Student(nickname: Nickname('Lua'), classroomId: 'c1');
      await _pump(
        tester,
        gateway: gateway,
        store: store,
        home: const AppShell(),
      );

      expect(find.byType(EnterClassScreen), findsNothing);
      expect(find.byType(AppNavigationBar), findsOneWidget);
    });

    testWidgets('the shell shows loading while it reads the student', (
      tester,
    ) async {
      final slow = Completer<StudentStore>();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [studentStoreProvider.overrideWith((ref) => slow.future)],
          child: MaterialApp(theme: AppTheme.light(), home: const AppShell()),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(EnterClassScreen), findsNothing);
      slow.complete(store);
      await tester.pumpAndSettle();
      expect(find.byType(EnterClassScreen), findsOneWidget);
    });

    test('SembastStudentStore saves and reads back the student', () async {
      final db = await newDatabaseFactoryMemory().openDatabase('student.db');
      final first = SembastStudentStore(db);
      expect(await first.load(), isNull);

      await first.save(Student(nickname: Nickname('José'), classroomId: 'c1'));
      final loaded = await SembastStudentStore(db).load();
      expect(loaded?.nickname.value, 'José');
      expect(loaded?.classroomId, 'c1');
    });

    test('SembastStudentStore ignores a damaged record', () async {
      final db = await newDatabaseFactoryMemory().openDatabase('damaged.db');
      await StoreRef<String, Object?>('app')
          .record('student')
          .put(db, {'nickname': 'x', 'classroomId': 'c1'});
      expect(await SembastStudentStore(db).load(), isNull);
      await StoreRef<String, Object?>('app').record('student').put(db, 'oops');
      expect(await SembastStudentStore(db).load(), isNull);
    });

    test('the simulated gateway accepts any valid code', () async {
      final result = await const SimulatedClassroomGateway().join(
        ClassCode('abc234'),
        Nickname('Lua'),
      );
      expect((result as Joined).student.classroomId, 'ABC234');
    });

    test('sessionProvider loads the saved student', () async {
      store.saved = Student(nickname: Nickname('Lua'), classroomId: 'c1');
      final container = ProviderContainer(
        overrides: [studentStoreProvider.overrideWith((ref) async => store)],
      );
      addTearDown(container.dispose);
      expect(
        (await container.read(sessionProvider.future))?.nickname.value,
        'Lua',
      );
    });
  });

  group('accessibility', () {
    final themes = {'light': AppTheme.light(), 'dark': AppTheme.dark()};
    for (final scale in [1.0, 2.0]) {
      themes.forEach((name, theme) {
        testWidgets('guidelines, $name theme, text x$scale', (tester) async {
          final handle = tester.ensureSemantics();
          await _pump(
            tester,
            gateway: gateway,
            store: store,
            theme: theme,
            textScale: scale,
          );
          // Show the errors too: they are part of the screen.
          await _fill(tester, 'zz', 'L!');
          await _enter(tester);
          expect(tester.takeException(), isNull);

          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        });
      });
    }
  });
}
