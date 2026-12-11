// Prints the contrast tables for docs/design-system.md from design/tokens/.
// Run in packages/design_system: dart run tool/contrast_report.dart
import 'dart:convert';
import 'dart:io';

import 'package:design_system/tokens.dart';

void main() {
  final root = Platform.script.resolve('../../../design/tokens/');
  Map<String, Object?> read(String name) =>
      jsonDecode(File.fromUri(root.resolve(name)).readAsStringSync())
          as Map<String, Object?>;
  stdout.write(
    contrastMarkdown(
      ContrastSpec.fromJson(read('contrast.json')),
      light: TokenSet.fromJson(read('color.light.json')),
      dark: TokenSet.fromJson(read('color.dark.json')),
    ),
  );
}
