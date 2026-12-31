import 'dart:async';

import 'package:app/app.dart';
import 'package:app/features/classroom/data/classroom_gateway.dart';
import 'package:app/features/classroom/data/student_store.dart';
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/lessons/data/supabase_progress_remote.dart';
import 'package:app/features/lessons/presentation/progress_sync_providers.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/empty_device.dart';
import '../../support/screen_pump.dart';
import '../../support/teacher_fakes.dart';

const _confirmText =
    'Seu progresso continua guardado na turma. Para entrar de novo, neste ou '
    'em outro aparelho, peça ao professor para liberar a troca de aparelho.';

const _unsentText =
    'Parte do seu progresso ainda não chegou ao servidor, porque não há '
    'conexão agora. Se sair, essa parte será perdida.';

const _removedNotice =
    'Você não está mais nesta turma neste aparelho. Para continuar, entre de '
    'novo com o código da turma.';

final _student = Student(nickname: Nickname('Lua'), classroomId: 'c1');

final _progress = StudentProgress(
  lessons: [
    const LessonProgress(moduleId: 'm1', lessonId: 'l1', completed: true),
  ],
);

final class _Queue implements SyncQueue {
  _Queue([this.waiting]);

  StudentProgress? waiting;

  @override
  Future<void> enqueue(StudentProgress progress) async =>
      waiting = waiting?.merge(progress) ?? progress;

  @override
  Future<StudentProgress?> pending() async => waiting;

  @override
  Future<void> markSent(StudentProgress sent) async => waiting = null;
}

/// Offline until [online] is set; while [answer] is set, waits for it.
final class _Remote implements ProgressRemote {
  bool online = false;
  Completer<void>? answer;
  Exception? error;
  final pushed = <StudentProgress>[];

  @override
  Future<StudentProgress> push(StudentProgress progress) async {
    await answer?.future;
    if (error case final error?) throw error;
    if (!online) throw Exception('offline');
    pushed.add(progress);
    return progress;
  }
}

final class _Gateway implements ClassroomGateway {
  int left = 0;

  @override
  Future<JoinResult> join(ClassCode code, Nickname nickname) async =>
      Joined(_student);

  @override
  Future<void> leave() async => left++;
}

void main() {
  late MemoryStudentStore store;
  late _Queue queue;
  late _Remote remote;
  late _Gateway gateway;

  setUp(() {
    store = MemoryStudentStore()..saved = _student;
    queue = _Queue(_progress);
    remote = _Remote();
    gateway = _Gateway();
  });

  Future<void> pumpApp(WidgetTester tester, {bool withServer = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          studentStoreProvider.overrideWith((ref) async => store),
          classroomGatewayProvider.overrideWithValue(gateway),
          if (withServer) progressRemoteProvider.overrideWithValue(remote),
          ...emptyDeviceOverrides(queue: queue),
        ],
        child: const App(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inDialog(String text) =>
      find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

  Future<void> tapInDialog(WidgetTester tester, String text) async {
    await tester.tap(inDialog(text));
    await tester.pumpAndSettle();
  }

  Future<void> openSignOut(WidgetTester tester) async {
    await tester.tap(
      find.descendant(of: find.byType(AppBar), matching: find.text('Sair')),
    );
    await tester.pumpAndSettle();
  }

  void expectSignedOut() {
    expect(find.byType(EnterClassScreen), findsOneWidget);
    expect(find.text(_removedNotice), findsNothing);
    expect(store.saved, isNull);
    expect(queue.waiting, isNull);
    expect(gateway.left, 1);
  }

  void expectStillIn() {
    expect(find.byType(EnterClassScreen), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(store.saved, _student);
    expect(gateway.left, 0);
  }

  testWidgets('the trail has a "Sair" button that asks first', (tester) async {
    await pumpApp(tester);

    await openSignOut(tester);

    expect(find.text('Sair da turma?'), findsOneWidget);
    expect(find.text(_confirmText), findsOneWidget);
    expect(inDialog('Cancelar'), findsOneWidget);
    expect(inDialog('Sair'), findsOneWidget);
    await expectGuidelines(tester);
  });

  testWidgets('"Cancelar" keeps the student', (tester) async {
    await pumpApp(tester);
    remote.online = true;

    await openSignOut(tester);
    await tapInDialog(tester, 'Cancelar');

    expectStillIn();
    expect(remote.pushed, isEmpty);
    expect(queue.waiting, _progress);
  });

  testWidgets('online, what is waiting is sent before going back to the '
      'entry screen, with no notice', (tester) async {
    await pumpApp(tester);
    remote.online = true;

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');

    expect(remote.pushed, [_progress]);
    expectSignedOut();
  });

  testWidgets('a message shows while the progress is being sent', (
    tester,
  ) async {
    await pumpApp(tester);
    remote
      ..online = true
      ..answer = Completer<void>();

    await openSignOut(tester);
    await tester.tap(inDialog('Sair'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Enviando seu progresso…'), findsOneWidget);
    expect(store.saved, _student);

    remote.answer!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Enviando seu progresso…'), findsNothing);
    expectSignedOut();
  });

  testWidgets('with nothing waiting, it leaves without a warning, even '
      'offline', (tester) async {
    queue.waiting = null;
    await pumpApp(tester);

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');

    expect(find.text(_unsentText), findsNothing);
    expectSignedOut();
  });

  testWidgets('offline with progress not sent, it warns that the progress '
      'will be lost; "Cancelar" keeps everything', (tester) async {
    await pumpApp(tester);

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');

    expect(find.text('Progresso não enviado'), findsOneWidget);
    expect(find.text(_unsentText), findsOneWidget);
    expect(inDialog('Sair mesmo assim'), findsOneWidget);
    await expectGuidelines(tester);

    await tapInDialog(tester, 'Cancelar');

    expectStillIn();
    expect(queue.waiting, _progress);
  });

  testWidgets('offline, "Sair mesmo assim" deletes the progress and '
      'leaves', (tester) async {
    await pumpApp(tester);

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');
    await tapInDialog(tester, 'Sair mesmo assim');

    expect(remote.pushed, isEmpty);
    expectSignedOut();
  });

  testWidgets('a build with no server warns before deleting what was '
      'recorded', (tester) async {
    await pumpApp(tester, withServer: false);

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');

    expect(find.text(_unsentText), findsOneWidget);
    await tapInDialog(tester, 'Sair mesmo assim');

    expectSignedOut();
  });

  testWidgets('if the server says the student is gone during the send, the '
      'entry screen shows the removal notice', (tester) async {
    await pumpApp(tester);
    remote.error = const NoStudentException(confirmed: true);

    await openSignOut(tester);
    await tapInDialog(tester, 'Sair');

    expect(find.byType(EnterClassScreen), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text(_removedNotice), findsOneWidget);
    expect(store.saved, isNull);
    expect(gateway.left, 1);
  });

  testWidgets('the dialogs fit text at 200%', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpApp(tester);

    await openSignOut(tester);
    expect(tester.takeException(), isNull);
    await tapInDialog(tester, 'Sair');

    expect(find.text(_unsentText), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
