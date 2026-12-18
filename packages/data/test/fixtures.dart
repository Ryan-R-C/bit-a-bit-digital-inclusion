import 'dart:io';
import 'dart:typed_data';

/// The example content of `packages/content`, which the validator checks.
const exampleContentRoot = '../content/test/fixtures/content';

/// Reads the example content into memory, keyed by path from the root.
Map<String, Uint8List> loadExampleContent() {
  final root = Directory(exampleContentRoot);
  return {
    for (final file in root.listSync(recursive: true).whereType<File>())
      file.path
          .substring(root.path.length + 1)
          .replaceAll(Platform.pathSeparator, '/'): file
          .readAsBytesSync(),
  };
}
