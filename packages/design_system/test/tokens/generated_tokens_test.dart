import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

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
      final dartExe = Platform.resolvedExecutable;
      final tempDir = Directory.systemTemp.createTempSync('tokens_test_');
      final tempFile = File('${tempDir.path}/tokens.g.dart');
      final process = Process.runSync(dartExe, [
        'run',
        'tool/generate_tokens.dart',
        '--output',
        tempFile.path,
      ], workingDirectory: repoRoot);

      expect(
        process.exitCode,
        0,
        reason: 'Generator failed: ${process.stderr}',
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
