import 'package:app/features/lessons/presentation/module_screen.dart';
import 'package:app/features/lessons/presentation/trail_screen.dart';
import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import 'module_test_support.dart';

void main() {
  testWidgets('shows level, points and overall progress on top', (
    tester,
  ) async {
    final device = await openDevice(tester, installed: true);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(progress: MemoryProgress(progressWithLesson1())),
    );

    // 10 points + 2 right answers = 12 points, level 1 of 50 points each.
    expect(find.text('Nível 1 · 12 pontos'), findsOneWidget);
    expect(find.textContaining('Faltam 38 pontos para o nível 2'), findsOne);
    expect(
      find.textContaining('Progresso geral: 1 de 2 lições concluídas'),
      findsOne,
    );
  });

  group('level boundaries', () {
    // RN-28 and RN-29: 10 points per completed lesson plus 1 per right
    // answer, one level every 50 points. Each list has the right answers of
    // each completed lesson.
    for (final (correctCounts, points, level, remaining, inLevel) in [
      ([2, 2, 2, 3], 49, 1, 'Falta 1 ponto para o nível 2', 0.98),
      ([2, 2, 3, 3], 50, 2, 'Faltam 50 pontos para o nível 3', 0.0),
      (List.filled(8, 5), 120, 3, 'Faltam 30 pontos para o nível 4', 0.4),
    ]) {
      testWidgets('$points points is level $level', (tester) async {
        final device = await openDevice(tester);
        await pumpScreen(
          tester,
          const TrailScreen(),
          device.overrides(
            progress: MemoryProgress(_progressWith(correctCounts)),
          ),
        );

        expect(find.text('Nível $level · $points pontos'), findsOneWidget);
        expect(find.text(remaining), findsOneWidget);
        final bar = tester.widget<AppProgressBar>(
          find.widgetWithText(AppProgressBar, remaining),
        );
        expect(bar.value, closeTo(inLevel, 1e-9));
      });
    }
  });

  testWidgets('a downloaded module shows its title from the content, '
      'state in words and Continuar', (tester) async {
    final device = await openDevice(tester, installed: true);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(progress: MemoryProgress(progressWithLesson1())),
    );

    expect(find.text('Módulo de exemplo'), findsOneWidget);
    expect(find.textContaining('Baixado · 1 de 2 lições'), findsOneWidget);
    expect(find.textContaining('Em andamento · 50%'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
    expect(find.text('Baixar'), findsNothing);

    await tester.tap(find.text('Continuar'));
    await settle(tester);
    expect(find.byType(ModuleScreen), findsOneWidget);
  });

  testWidgets('a module that is not downloaded shows its size and Baixar', (
    tester,
  ) async {
    final device = await openDevice(tester, extraModule: true);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(remote: FixtureRemote()),
    );

    expect(find.textContaining('Não baixado'), findsNWidgets(2));
    expect(find.text('Outro módulo'), findsOneWidget);
    expect(find.textContaining('Para baixar · 3,0 MB'), findsOneWidget);
    expect(find.text('Baixar (3,0 MB)'), findsOneWidget);
    expect(find.text('Continuar'), findsNothing);
  });

  testWidgets('a newer version shows the update notice', (tester) async {
    final device = await openDevice(tester, installed: true);
    await tester.runAsync(
      () => ModuleIndex(device.storage.db)
          .saveContent(catalog: catalogWithVersion(2), rules: fixtureRules()),
    );
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(remote: FixtureRemote()),
    );

    expect(find.textContaining('Há uma versão nova de'), findsOneWidget);
    expect(find.text('Continuar'), findsOneWidget);
  });

  testWidgets('without a content origin nothing offers a download', (
    tester,
  ) async {
    final device = await openDevice(tester, extraModule: true);
    await pumpScreen(tester, const TrailScreen(), device.overrides());

    expect(find.textContaining('Baixar'), findsNothing);
    expect(find.textContaining('Procurar módulos'), findsNothing);
    expect(
      find.textContaining('não tem de onde baixar os módulos'),
      findsOneWidget,
    );
  });

  testWidgets('empty list explains what to do', (tester) async {
    final device = await openDevice(tester, withCatalog: false);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(remote: FixtureRemote()),
    );

    expect(find.textContaining('Ainda não há módulos'), findsOneWidget);
    expect(find.text('Procurar módulos novos'), findsOneWidget);
  });

  testWidgets('searching for new modules fetches the catalog', (tester) async {
    final device = await openDevice(tester, withCatalog: false);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(remote: FixtureRemote()),
    );

    await tester.tap(find.text('Procurar módulos novos'));
    await settle(tester);

    expect(find.textContaining('Para baixar'), findsOneWidget);
    expect(find.textContaining('Nível 1 · 0 pontos'), findsOneWidget);
  });

  testWidgets('a failed search says there is no internet', (tester) async {
    final device = await openDevice(tester, withCatalog: false);
    await pumpScreen(
      tester,
      const TrailScreen(),
      device.overrides(remote: _OfflineRemote()),
    );

    await tester.tap(find.text('Procurar módulos novos'));
    await settle(tester);

    expect(find.textContaining('Sem internet agora'), findsOneWidget);
  });

  group('download', () {
    testWidgets('shows progress, then the module as downloaded', (
      tester,
    ) async {
      final device = await openDevice(tester, extraModule: false);
      final remote = GatedRemote();
      await pumpScreen(
        tester,
        const TrailScreen(),
        device.overrides(remote: remote),
      );

      await tester.tap(find.textContaining('Baixar ('));
      await tester.pump();
      expect(find.textContaining('Baixando'), findsOneWidget);
      expect(find.byType(AppProgressBar), findsNWidgets(3));
      expect(find.textContaining('Baixar ('), findsNothing);

      remote.release.complete();
      await settle(tester);

      expect(find.textContaining('Baixando'), findsNothing);
      expect(find.text('Módulo de exemplo'), findsOneWidget);
      expect(find.textContaining('Baixado · 0 de 2 lições'), findsOneWidget);
      expect(find.text('Continuar'), findsOneWidget);
    });

    Future<void> failWith(
      WidgetTester tester,
      Object error,
      String expectedText, {
      ModuleDownloader? Function(TestDevice)? downloader,
    }) async {
      final device = await openDevice(tester);
      await pumpScreen(
        tester,
        const TrailScreen(),
        device.overrides(
          remote: FailingRemote(error),
          downloader: downloader?.call(device),
        ),
      );
      await tester.tap(find.textContaining('Baixar ('));
      await settle(tester);

      expect(find.textContaining(expectedText), findsOneWidget);
      expect(find.text('Tentar de novo'), findsOneWidget);
      expect(find.text('Continuar'), findsNothing);
    }

    testWidgets('no internet', (tester) async {
      await failWith(
        tester,
        const ContentUnavailableException('offline'),
        'Sem internet agora',
      );
    });

    testWidgets('corrupt file', (tester) async {
      await failWith(
        tester,
        const CorruptDownloadException('module.json'),
        'veio com defeito',
      );
    });

    testWidgets('not enough space says how much the module needs', (
      tester,
    ) async {
      await failWith(
        tester,
        const NotEnoughSpaceException(5 * 1024 * 1024),
        'Libere pelo menos 5,0 MB',
      );
    });

    testWidgets('the downloader itself reports the missing space', (
      tester,
    ) async {
      await failWith(
        tester,
        const ContentUnavailableException('unused'),
        'Libere pelo menos 0,1 MB',
        downloader: (device) => ModuleDownloader(
          remote: FixtureRemote(),
          blobs: device.storage.blobs,
          index: ModuleIndex(device.storage.db),
          space: const FixedSpace(10),
        ),
      );
    });

    testWidgets('Tentar de novo downloads again', (tester) async {
      final device = await openDevice(tester);
      final remote = _FlakyRemote();
      await pumpScreen(
        tester,
        const TrailScreen(),
        device.overrides(remote: remote),
      );

      await tester.tap(find.textContaining('Baixar ('));
      await settle(tester);
      expect(find.text('Tentar de novo'), findsOneWidget);

      remote.works = true;
      await tester.tap(find.text('Tentar de novo'));
      await settle(tester);
      expect(find.text('Continuar'), findsOneWidget);
    });
  });

  group('guidelines', () {
    for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 2.0)]) {
      testWidgets('dark: $dark, text x$scale', (tester) async {
        final device = await openDevice(
          tester,
          installed: true,
          extraModule: true,
        );
        await pumpScreen(
          tester,
          const TrailScreen(),
          device.overrides(
            remote: FixtureRemote(),
            progress: MemoryProgress(progressWithLesson1()),
          ),
          dark: dark,
          textScale: scale,
        );
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
      });
    }

    for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 2.0)]) {
      group('states (dark: $dark, text x$scale)', () {
        Future<void> expectGuidelines(WidgetTester tester) async {
          await expectAccessible(tester);
          expect(tester.takeException(), isNull);
        }

        testWidgets('while downloading', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester);
          final remote = GatedRemote();
          await pumpScreen(
            tester,
            const TrailScreen(),
            device.overrides(remote: remote),
            dark: dark,
            textScale: scale,
          );
          await tester.tap(find.textContaining('Baixar ('));
          await settle(tester);

          expect(find.textContaining('Baixando'), findsOneWidget);
          await expectGuidelines(tester);

          remote.release.complete();
          await settle(tester);
          handle.dispose();
        });

        testWidgets('after a failed download', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester);
          await pumpScreen(
            tester,
            const TrailScreen(),
            device.overrides(
              remote: FailingRemote(
                const ContentUnavailableException('offline'),
              ),
            ),
            dark: dark,
            textScale: scale,
          );
          await tester.tap(find.textContaining('Baixar ('));
          await settle(tester);

          expect(find.text('Tentar de novo'), findsOneWidget);
          await expectGuidelines(tester);
          handle.dispose();
        });

        testWidgets('empty, then a failed search', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester, withCatalog: false);
          await pumpScreen(
            tester,
            const TrailScreen(),
            device.overrides(remote: _OfflineRemote()),
            dark: dark,
            textScale: scale,
          );

          expect(find.textContaining('Ainda não há módulos'), findsOneWidget);
          await expectGuidelines(tester);

          await tester.tap(find.text('Procurar módulos novos'));
          await settle(tester);

          expect(find.textContaining('Sem internet agora'), findsOneWidget);
          await expectGuidelines(tester);
          handle.dispose();
        });

        testWidgets('empty without a content origin', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester, withCatalog: false);
          await pumpScreen(
            tester,
            const TrailScreen(),
            device.overrides(),
            dark: dark,
            textScale: scale,
          );

          expect(find.textContaining('de onde baixar'), findsOneWidget);
          await expectGuidelines(tester);
          handle.dispose();
        });

        testWidgets('when the device data cannot be opened', (tester) async {
          final handle = tester.ensureSemantics();
          final device = await openDevice(tester);
          await pumpScreen(
            tester,
            const TrailScreen(),
            device.overrides(progress: BrokenProgress()),
            dark: dark,
            textScale: scale,
          );

          expect(
            find.textContaining('Não foi possível abrir os módulos'),
            findsOneWidget,
          );
          await expectGuidelines(tester);
          handle.dispose();
        });
      });
    }
  });
}

/// One completed lesson per entry, with that many right answers.
StudentProgress _progressWith(List<int> correctCounts) => StudentProgress(
  lessons: [
    for (final (index, correct) in correctCounts.indexed)
      LessonProgress(
        moduleId: 'example-module',
        lessonId: 'lesson-$index',
        best: LessonScore(correctCount: correct, questionCount: correct),
        completed: true,
      ),
  ],
);

class _OfflineRemote extends FixtureRemote {
  @override
  Future<String> fetchText(String path) async =>
      throw const ContentUnavailableException('offline');
}

class _FlakyRemote extends FixtureRemote {
  bool works = false;

  @override
  Stream<List<int>> fetchBytes(String path, {int start = 0}) => works
      ? super.fetchBytes(path, start: start)
      : Stream.error(const ContentUnavailableException('offline'));
}
