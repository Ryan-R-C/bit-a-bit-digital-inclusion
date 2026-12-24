import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Share of pixels a screen golden may differ by: about 29 pixels on a
/// 360x800 screen. Much stricter than the design system's 0.005, because on a
/// whole screen 0.005 lets a changed word pass (review of #26: a changed
/// heading differed by 0.05%). All goldens matched exactly (0%) on Linux x64
/// when they were made; raise this only to just above noise measured in CI.
const goldenTolerance = 0.0001;

/// Loads the real fonts (not Ahem), so the screen goldens show real line
/// breaks, and compares goldens with [goldenTolerance]. Same setup as
/// `packages/design_system/test/flutter_test_config.dart`; the app runs its
/// tests from `app/`, so the font comes from the design system folder.
///
/// It sits in `test/golden/` on purpose: the other app tests keep the Ahem
/// test font, because `textContrastGuideline` reads the colors from the
/// pixels inside each text's box. With Ahem every glyph is a solid block of
/// the text color; with real glyphs the anti-aliased edges outnumber the
/// solid pixels in small text, and the guideline reports a false low
/// contrast (for example 2.03 for helper text drawn in `onSurfaceVariant`,
/// which the token contrast report measures at well above 4.5).
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _load(
    'packages/design_system/Atkinson Hyperlegible Next',
    File(
      '../packages/design_system/fonts/AtkinsonHyperlegibleNext-Variable.ttf',
    ),
  );
  final materialFonts = _flutterRoot();
  if (materialFonts == null) {
    throw StateError(
      'Material icon font not found under the Flutter SDK: the goldens would '
      'draw icons as boxes.',
    );
  }
  await _load(
    'MaterialIcons',
    File('${materialFonts.path}/MaterialIcons-Regular.otf'),
  );
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = _TolerantComparator(local.basedir.resolve('x'));
  }
  await testMain();
}

Future<void> _load(String family, File file) async {
  final bytes = file.readAsBytesSync();
  await (FontLoader(
    family,
  )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
}

/// The SDK folder with the Material icon font, found from the test runner.
Directory? _flutterRoot() {
  var dir = File(Platform.resolvedExecutable).parent;
  while (dir.parent.path != dir.path) {
    final fonts = Directory('${dir.path}/bin/cache/artifacts/material_fonts');
    if (fonts.existsSync()) return fonts;
    dir = dir.parent;
  }
  return null;
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (result.passed || result.diffPercent <= goldenTolerance) {
      result.dispose();
      return true;
    }
    final error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}
