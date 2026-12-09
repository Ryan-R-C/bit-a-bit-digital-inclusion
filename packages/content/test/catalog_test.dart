import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late MemorySource source;

  setUp(() => source = loadExample());

  void editModuleEntry(void Function(Map<String, Object?>) edit) => editJson(
    source,
    catalogFile,
    (json) => edit(objectAt(listAt(json, 'modules'), 0)),
  );

  test('a missing catalog is rejected', () {
    source.delete(catalogFile);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.missingFile, at: catalogFile),
    );
  });

  test('RN-06: a catalog version that differs from the module is rejected', () {
    editModuleEntry((entry) => entry['version'] = 2);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.catalogMismatch, at: '#/modules/0/version'),
    );
  });

  test('a catalog size that differs from the module is rejected', () {
    editModuleEntry((entry) => entry['sizeBytes'] = 1);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.catalogMismatch, at: '#/modules/0/sizeBytes'),
    );
  });

  test('a catalog entry without a module directory is rejected', () {
    editModuleEntry((entry) => entry['id'] = 'missing-module');
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.missingFile, at: 'modules/missing-module'),
    );
  });

  test('a module directory missing from the catalog is rejected', () {
    editJson(source, catalogFile, (json) => json['modules'] = <Object?>[]);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.notInCatalog, at: moduleDir),
    );
  });

  test('module errors are reported by the content validation', () {
    editJson(source, lesson1File, (json) => json.remove('title'));
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.missingField, at: '$lesson1File#/title'),
    );
  });

  test('an empty catalog without modules is valid', () {
    final empty = MemorySource({})
      ..writeString(catalogFile, '{"schemaVersion": 1, "modules": []}')
      ..writeString(rulesFile, source.readString(rulesFile));
    expectReport(validateContent(empty), hasNoErrors());
  });

  group('RN-33 the catalog lists each file with its SHA-256', () {
    test('a file missing from the list is rejected', () {
      editModuleEntry((entry) => listAt(entry, 'files').removeAt(0));
      expectReport(
        validateContent(source),
        hasIssue(IssueCode.catalogMismatch, at: '#/modules/0/files'),
      );
    });

    test('a listed file that does not exist is rejected', () {
      editModuleEntry(
        (entry) => listAt(
          entry,
          'files',
        ).add({'path': 'media/ghost.webp', 'sizeBytes': 1, 'sha256': 'a' * 64}),
      );
      expectReport(
        validateContent(source),
        hasIssue(IssueCode.catalogMismatch, at: '#/modules/0/files'),
      );
    });

    test('a wrong hash is rejected', () {
      editModuleEntry(
        (entry) => objectAt(listAt(entry, 'files'), 0)['sha256'] = '0' * 64,
      );
      expectReport(
        validateContent(source),
        hasIssue(IssueCode.catalogMismatch, at: '#/modules/0/files/0/sha256'),
      );
    });

    test('a hash that is not 64 lowercase hex digits is rejected', () {
      editModuleEntry(
        (entry) => objectAt(listAt(entry, 'files'), 0)['sha256'] = 'ABC',
      );
      expectReport(
        validateContent(source),
        hasIssue(IssueCode.invalidValue, at: '#/modules/0/files/0/sha256'),
      );
    });

    test('a wrong file size is rejected', () {
      editModuleEntry(
        (entry) => objectAt(listAt(entry, 'files'), 0)['sizeBytes'] = 1,
      );
      expectReport(
        validateContent(source),
        hasIssue(
          IssueCode.catalogMismatch,
          at: '#/modules/0/files/0/sizeBytes',
        ),
      );
    });
  });
}
