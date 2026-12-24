import 'dart:async';

import 'package:app/features/lessons/data/data_providers.dart';
import 'package:app/features/lessons/data/narration_player.dart';
import 'package:app/features/lessons/presentation/narration_bar.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../challenges/challenge_fakes.dart';
import 'module_test_support.dart' show expectAccessible;

const _key = 'm1/1/media/l1.mp3';
const _audio = LessonAudio(
  file: 'media/l1.mp3',
  duration: Duration(minutes: 3, seconds: 20),
);

class _FakeNarrations implements NarrationRepository {
  _FakeNarrations(this.key);

  final String? key;

  @override
  Future<String?> narrationKey(String moduleId, String lessonId) async =>
      moduleId == 'm1' && lessonId == 'l1' ? key : null;
}

class _FakePlayer implements NarrationPlayer {
  _FakePlayer({this.failToOpen = false});

  final bool failToOpen;
  final _status = StreamController<NarrationStatus>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  String? opened;
  var plays = 0;
  var pauses = 0;
  final speeds = <double>[];
  var disposed = false;

  void emit(NarrationStatus status) => _status.add(status);
  void at(Duration position) => _position.add(position);

  @override
  Stream<NarrationStatus> get status => _status.stream;

  @override
  Stream<Duration> get position => _position.stream;

  @override
  Future<void> open(String key) async {
    if (failToOpen) throw StateError('broken file');
    opened = key;
  }

  @override
  Future<void> play() async => plays++;

  @override
  Future<void> pause() async => pauses++;

  @override
  Future<void> setSpeed(double speed) async => speeds.add(speed);

  @override
  Future<void> dispose() async => disposed = true;
}

Future<(Harness, _FakePlayer)> _pump(
  WidgetTester tester, {
  String? key = _key,
  bool failToOpen = false,
  bool dark = false,
  double textScale = 1,
}) async {
  final harness = Harness();
  final player = _FakePlayer(failToOpen: failToOpen);
  tester.view
    ..physicalSize = const Size(400, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...harness.overrides,
        narrationRepositoryProvider.overrideWith(
          (ref) async => _FakeNarrations(key),
        ),
        narrationPlayerFactoryProvider.overrideWith(
          (ref) async =>
              () => player,
        ),
      ],
      child: MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: const Scaffold(
          body: NarrationBar(moduleId: 'm1', lessonId: 'l1', audio: _audio),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return (harness, player);
}

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(AppButton, label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows nothing when the narration file is not on the device', (
    tester,
  ) async {
    await _pump(tester, key: null);

    expect(find.byType(AppButton), findsNothing);
    expect(find.textContaining('narração'), findsNothing);
  });

  testWidgets('offers the narration with its length, before opening it', (
    tester,
  ) async {
    final (_, player) = await _pump(tester);

    expect(find.text('Narração'), findsOneWidget);
    expect(find.text('0:00 de 3:20'), findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Ouvir narração'), findsOneWidget);
    expect(player.opened, isNull);
  });

  testWidgets('plays, pauses and continues', (tester) async {
    final (_, player) = await _pump(tester);

    await _tap(tester, 'Ouvir narração');
    expect(player.opened, _key);
    expect(player.plays, 1);

    player.emit(NarrationStatus.playing);
    await tester.pumpAndSettle();
    await _tap(tester, 'Pausar');
    expect(player.pauses, 1);

    player.emit(NarrationStatus.paused);
    await tester.pumpAndSettle();
    await _tap(tester, 'Continuar');
    expect(player.plays, 2);
    expect(player.opened, _key);
  });

  testWidgets('shows where the playback is', (tester) async {
    final (_, player) = await _pump(tester);
    await _tap(tester, 'Ouvir narração');

    player.at(const Duration(minutes: 1, seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('1:05 de 3:20'), findsOneWidget);
  });

  testWidgets('the speed goes 1x, 1,25x, 1,5x, 0,75x and back to 1x', (
    tester,
  ) async {
    final (_, player) = await _pump(tester);

    await _tap(tester, 'Velocidade: 1x');
    await _tap(tester, 'Velocidade: 1,25x');
    await _tap(tester, 'Velocidade: 1,5x');
    await _tap(tester, 'Velocidade: 0,75x');

    expect(find.widgetWithText(AppButton, 'Velocidade: 1x'), findsOneWidget);
    // The player opens on the first play, with the speed chosen before.
    expect(player.speeds, isEmpty);
    await _tap(tester, 'Velocidade: 1x');
    await _tap(tester, 'Ouvir narração');
    expect(player.speeds, [1.25]);
    await _tap(tester, 'Velocidade: 1,25x');
    expect(player.speeds, [1.25, 1.5]);
  });

  testWidgets('listening to the end saves it once, for the medal (RN-30)', (
    tester,
  ) async {
    final (harness, player) = await _pump(tester);
    await _tap(tester, 'Ouvir narração');

    player.emit(NarrationStatus.completed);
    await tester.pumpAndSettle();

    expect(find.text('Você ouviu a narração até o fim.'), findsOneWidget);
    expect(harness.progress.saved, hasLength(1));
    expect(
      harness.progress.saved.single.lesson('m1', 'l1').narrationCompleted,
      isTrue,
    );
    expect(harness.queue.enqueued, hasLength(1));

    await _tap(tester, 'Ouvir de novo');
    expect(player.plays, 2);
    player
      ..emit(NarrationStatus.playing)
      ..emit(NarrationStatus.completed);
    await tester.pumpAndSettle();
    expect(harness.progress.saved, hasLength(1));
  });

  testWidgets('says so when the narration cannot be played', (tester) async {
    await _pump(tester, failToOpen: true);

    await _tap(tester, 'Ouvir narração');

    expect(find.text('Não foi possível tocar a narração.'), findsOneWidget);
  });

  testWidgets('disposes the player when the lesson closes', (tester) async {
    final (_, player) = await _pump(tester);
    await _tap(tester, 'Ouvir narração');

    await tester.pumpWidget(const SizedBox());

    expect(player.disposed, isTrue);
  });

  for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 2.0)]) {
    group('accessibility guidelines (dark: $dark, text x$scale)', () {
      testWidgets('before playing', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, dark: dark, textScale: scale);

        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('after the narration ended', (tester) async {
        final handle = tester.ensureSemantics();
        final (_, player) = await _pump(tester, dark: dark, textScale: scale);
        await _tap(tester, 'Ouvir narração');
        player.emit(NarrationStatus.completed);
        await tester.pumpAndSettle();

        expect(find.text('Você ouviu a narração até o fim.'), findsOneWidget);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('when the narration cannot be played', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, failToOpen: true, dark: dark, textScale: scale);
        await _tap(tester, 'Ouvir narração');

        expect(find.text('Não foi possível tocar a narração.'), findsOneWidget);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    });
  }
}
