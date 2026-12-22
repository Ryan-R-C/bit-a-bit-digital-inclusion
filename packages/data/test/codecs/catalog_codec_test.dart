import 'dart:convert';

import 'package:data/data.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  test('RN-33 reads each module with its files, sizes and hashes', () {
    final catalog = decodeCatalog(
      utf8.decode(loadExampleContent()['catalog.json']!),
    );

    final entry = catalog.modules.single;
    expect(entry.id, 'example-module');
    expect(entry.title, 'Módulo de exemplo');
    expect(entry.version, 1);
    expect(entry.files.map((file) => file.path), contains('module.json'));
    expect(
      entry.files.fold(0, (sum, file) => sum + file.sizeBytes),
      entry.sizeBytes,
    );
    expect(entry.files.first.sha256, hasLength(64));
    expect(catalog.entry('example-module'), entry);
    expect(catalog.entry('missing'), isNull);
  });

  test('rejects a file path that leaves the module directory', () {
    final json = jsonEncode({
      'schemaVersion': 1,
      'modules': [
        {
          'id': 'm',
          'title': 'M',
          'version': 1,
          'sizeBytes': 1,
          'files': [
            {'path': '../secret', 'sizeBytes': 1, 'sha256': 'a' * 64},
          ],
        },
      ],
    });

    expect(() => decodeCatalog(json), throwsFormatException);
  });

  test('rejects an entry without a title', () {
    final json = jsonEncode({
      'schemaVersion': 1,
      'modules': [
        {'id': 'm', 'version': 1, 'sizeBytes': 0, 'files': <Object?>[]},
      ],
    });

    expect(() => decodeCatalog(json), throwsFormatException);
  });

  test('rejects an unknown schema version', () {
    expect(
      () => decodeCatalog('{"schemaVersion": 2, "modules": []}'),
      throwsFormatException,
    );
  });
}
