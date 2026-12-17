import 'package:app/features/lessons/presentation/module_update_notice.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('sizes are in MB with a comma, rounded up', () {
    expect(formatMegabytes(4979), '0,1 MB');
    expect(formatMegabytes(1024 * 1024), '1,0 MB');
    expect(formatMegabytes((2.41 * 1024 * 1024).round()), '2,5 MB');
    expect(formatMegabytes(15 * 1024 * 1024), '15,0 MB');
  });

  var downloads = 0;
  setUp(() => downloads = 0);

  Future<void> pump(WidgetTester tester, {required bool isUpdate}) =>
      tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: ModuleUpdateNotice(
              moduleTitle: 'História da Computação',
              downloadBytes: 3 * 1024 * 1024,
              isUpdate: isUpdate,
              onDownload: () => downloads++,
            ),
          ),
        ),
      );

  testWidgets(
      'an update shows the size, suggests the school Wi-Fi and '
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

  testWidgets('meets the accessibility guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, isUpdate: true);

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
