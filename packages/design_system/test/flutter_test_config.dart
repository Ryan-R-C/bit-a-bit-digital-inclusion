/// Test configuration for the design system package.
///
/// - Loads Atkinson Hyperlegible Next variable font for golden tests.
/// - Registers the OFL license via LicenseRegistry.
/// - Sets 0.5% tolerance for golden comparisons.
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Tolerance comparator for goldens (0.5% = 0.005).
class _TolerantGoldenFileComparator extends LocalFileComparator {
  /// Creates a comparator with [precisionTolerance] as the max allowed
  /// percentage of differing pixels.
  _TolerantGoldenFileComparator(Uri testFile, {required this.precisionTolerance})
      : assert(0 <= precisionTolerance && precisionTolerance <= 1),
        super(testFile);

  final double precisionTolerance;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final ComparisonResult result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    final bool passed = result.passed || result.diffPercent <= precisionTolerance;
    if (passed) {
      result.dispose();
      return true;
    }
    final String error = await generateFailureOutput(result, golden, basedir);
    result.dispose();
    throw FlutterError(error);
  }
}

/// Loads custom fonts and registers licenses before tests.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Load the custom variable font.
  final loader = FontLoader('Atkinson Hyperlegible Next')
    ..addFontFromAsset('fonts/AtkinsonHyperlegibleNext-Variable.ttf');
  await loader.load();

  // Register the OFL license (idempotent guard).
  _registerDesignSystemLicenses();

  // Set golden comparator with 0.5% tolerance.
  goldenFileComparator = _TolerantGoldenFileComparator(
    Uri.parse('packages/design_system/test/'),
    precisionTolerance: 0.005,
  );

  await testMain();
}

/// Guard to ensure licenses are only registered once.
bool _licensesRegistered = false;

Future<void> _registerDesignSystemLicenses() async {
  if (_licensesRegistered) return;
  _licensesRegistered = true;

  final oflText = await rootBundle.loadString('packages/design_system/fonts/OFL.txt');
  LicenseRegistry.addLicense(
    Stream.value(
      LicenseEntry(
        ['design_system'],
        oflText,
        url: 'https://github.com/google/fonts/tree/main/ofl/atkinsonhyperlegiblenext',
      ),
    ),
  );
}