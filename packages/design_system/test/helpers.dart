import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps [child] in the app theme, on a phone screen [width] dp wide
/// (400 by default; 320 is an entry-level phone).
Future<void> pumpComponent(
  WidgetTester tester,
  Widget child, {
  bool dark = false,
  double textScale = 1,
  bool scroll = true,
  double width = 400,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      home: MediaQuery.withClampedTextScaling(
        minScaleFactor: textScale,
        maxScaleFactor: textScale,
        child: Scaffold(
          body: scroll
              ? SingleChildScrollView(
                  padding: const EdgeInsets.all(SpaceTokens.md),
                  child: child,
                )
              : child,
        ),
      ),
    ),
  );
}
