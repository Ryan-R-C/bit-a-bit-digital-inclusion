import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Finds the `dart` executable. In flutter test, `Platform.resolvedExecutable`
/// is `flutter_tester`, so dart lives relative to it under
/// `bin/cache/dart-sdk/bin/`; fall back to `dart` in PATH (CI).
String _findDart() {
  final sep = Platform.pathSeparator;
  final exe = Platform.isWindows ? 'dart.exe' : 'dart';
  // flutter_tester is at <flutter>/bin/cache/artifacts/engine/<platform>/;
  // dart-sdk is at <flutter>/bin/cache/dart-sdk/bin/.
  final testerPath = File(Platform.resolvedExecutable);
  // .../flutter/bin/cache/artifacts/engine/<platform>/flutter_tester.exe
  // -> 6 parents up = <flutter>
  final flutterRoot = testerPath.parent.parent.parent.parent.parent.parent.path;
  final candidate =
      '$flutterRoot${sep}bin${sep}cache${sep}dart-sdk${sep}bin$sep$exe';
  if (File(candidate).existsSync()) {
    return candidate;
  }
  // Some setups put dart directly next to flutter (flutter/bin/cache/dart-sdk moved)
  final candidate2 =
      '$flutterRoot${sep}bin${sep}cache${sep}artifacts${sep}engine${sep}..${sep}..${sep}dart-sdk${sep}bin$sep$exe';
  if (File(candidate2).existsSync()) {
    return candidate2;
  }
  return exe; // rely on PATH
}

void main() {
  group('Generated tokens match generator output', () {
    test('tokens.g.dart matches tool/generate_tokens.dart output', () {
      final generatedFile = File('lib/src/generated/tokens.g.dart');
      expect(
        generatedFile.existsSync(),
        isTrue,
        reason: 'Run `dart run tool/generate_tokens.dart` first.',
      );

      // Regenerate in-memory and compare (excludes header comment with timestamp).
      final repoRoot = Directory.current.parent.parent.path;
      final tempDir = Directory.systemTemp.createTempSync('tokens_test_');
      final tempFile = File('${tempDir.path}/tokens.g.dart');

      final dartExe = _findDart();

      final process = Process.runSync(dartExe, [
        'run',
        'tool/generate_tokens.dart',
        '--output',
        tempFile.path,
      ], workingDirectory: repoRoot);

      expect(
        process.exitCode,
        0,
        reason: 'Generator failed (dart=$dartExe): ${process.stderr}',
      );

      final expected = tempFile.readAsStringSync().trim();
      final actual = generatedFile.readAsStringSync().trim();

      // Allow only the header comment (// Generated on ...) to differ.
      final expectedNoHeader = expected
          .split('\n')
          .where((l) => !l.startsWith('// Generated'))
          .join('\n');
      final actualNoHeader = actual
          .split('\n')
          .where((l) => !l.startsWith('// Generated'))
          .join('\n');

      expect(
        actualNoHeader,
        expectedNoHeader,
        reason: 'Generated tokens out of date. Run `dart run tool/generate_tokens.dart`.',
      );
    });
  });
}
