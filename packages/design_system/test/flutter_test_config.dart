import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Share of pixels a golden may differ by (plan, question 4): font
/// rasterization can change a few pixels between machines.
const goldenTolerance = 0.005;

/// Loads the real fonts (not Ahem), so goldens show real line breaks, and
/// compares goldens with [goldenTolerance].
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  await _load(
    'packages/design_system/Atkinson Hyperlegible Next',
    File('fonts/AtkinsonHyperlegibleNext-Variable.ttf'),
  );
  final materialFonts = _flutterRoot();
  if (materialFonts != null) {
    await _load(
      'MaterialIcons',
      File('${materialFonts.path}/MaterialIcons-Regular.otf'),
    );
  }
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
