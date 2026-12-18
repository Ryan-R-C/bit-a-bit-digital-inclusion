// Writes lib/src/generated/tokens.g.dart from design/tokens/.
// Run in packages/design_system: dart run tool/generate_tokens.dart
import 'dart:convert';
import 'dart:io';

import 'package:design_system/tokens.dart';

void main() {
  final root = Platform.script.resolve('../../../design/tokens/');
  TokenSet read(String name) => TokenSet.fromJson(
    jsonDecode(File.fromUri(root.resolve(name)).readAsStringSync())
        as Map<String, Object?>,
  );
  final target = File.fromUri(
    Platform.script.resolve('../lib/src/generated/tokens.g.dart'),
  );
  target.writeAsStringSync(
    generateTokensSource(
      light: read('color.light.json'),
      dark: read('color.dark.json'),
      typography: read('typography.json'),
      dimension: read('dimension.json'),
    ),
  );
  stdout.writeln('Wrote ${target.path}');
}
