import 'package:app/features/lessons/presentation/module_update_notice.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'module_test_support.dart';

void main() {
  test('sizes are in MB with a comma, rounded up', () {
    expect(formatMegabytes(4979), '0,1 MB');
    expect(formatMegabytes(1024 * 1024), '1,0 MB');
    expect(formatMegabytes((2.41 * 1024 * 1024).round()), '2,5 MB');
    expect(formatMegabytes(15 * 1024 * 1024), '15,0 MB');
  });

  var downloads = 0;
  setUp(() => downloads = 0);

  // A narrow phone, with the notice inside a scroll view as on the trail.
  Future<void> pump(
    WidgetTester tester, {
    required bool isUpdate,
    bool dark = false,
    double textScale = 1,
  }) {
    tester.view
      ..physicalSize = const Size(400, 900)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        theme: dark ? AppTheme.dark() : AppTheme.light(),
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: Scaffold(
          body: ListView(
            children: [
              ModuleUpdateNotice(
                moduleTitle: 'História da Computação',
                downloadBytes: 3 * 1024 * 1024,
                isUpdate: isUpdate,
                onDownload: () => downloads++,
              ),
            ],
          ),
        ),
      ),
    );
  }

  testWidgets('an update shows the size, suggests the school Wi-Fi and '
      'keeps the current version', (tester) async {
    await pump(tester, isUpdate: true);

    expect(
      find.text('Há uma versão nova de "História da Computação" (3,0 MB).'),
      findsOneWidget,
    );
    expect(find.text('Se puder, baixe no Wi-Fi da escola.'), findsOneWidget);
    expect(
      find.textContaining('continua usando a versão atual'),
      findsOneWidget,
    );
    expect(downloads, 0);
  });

  testWidgets('downloads only when the student taps the button', (
    tester,
  ) async {
    await pump(tester, isUpdate: false);

    expect(find.textContaining('disponível para baixar'), findsOneWidget);
    await tester.tap(find.text('Baixar agora (3,0 MB)'));
    expect(downloads, 1);
  });

  for (final (dark, scale) in [(false, 1.0), (true, 1.0), (false, 2.0)]) {
    for (final isUpdate in [true, false]) {
      testWidgets('meets the accessibility guidelines (dark: $dark, '
          'text x$scale, update: $isUpdate)', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, isUpdate: isUpdate, dark: dark, textScale: scale);

        expect(find.text('Baixar agora (3,0 MB)'), findsOneWidget);
        await expectAccessible(tester);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });
    }
  }
}
