import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late MemorySource source;

  setUp(() => source = loadExample());

  ValidationReport validate() => validateExampleModule(source);

  test('a file that is not valid JSON is rejected', () {
    source.writeString(lesson1File, '{ "id": ');
    expectReport(validate(), hasIssue(IssueCode.invalidJson, at: lesson1File));
  });

  test('a missing module.json is rejected', () {
    source.delete(moduleFile);
    expectReport(validate(), hasIssue(IssueCode.missingFile, at: moduleFile));
  });

  test('a missing required field is rejected with its path', () {
    editJson(source, moduleFile, (json) => json.remove('title'));
    expectReport(
      validate(),
      hasIssue(IssueCode.missingField, at: '$moduleFile#/title'),
    );
  });

  test('a field with the wrong type is rejected', () {
    editJson(source, moduleFile, (json) => json['version'] = '1');
    expectReport(
      validate(),
      hasIssue(IssueCode.wrongType, at: '$moduleFile#/version'),
    );
  });

  test('an unknown field is rejected, to catch typos', () {
    editJson(source, lesson1File, (json) => json['tittle'] = 'x');
    expectReport(
      validate(),
      hasIssue(IssueCode.unknownField, at: '$lesson1File#/tittle'),
    );
  });

  test(r'a "$schema" field is accepted, for editor support', () {
    editJson(source, moduleFile, (json) => json[r'$schema'] = 'x.json');
    expectReport(validate(), hasNoErrors());
  });

  test('an id that is not lowercase kebab-case is rejected', () {
    editJson(source, moduleFile, (json) => json['id'] = 'Example Module');
    expectReport(validate(), hasIssue(IssueCode.invalidId, at: '#/id'));
  });

  test('the module id must match its directory name', () {
    editJson(source, moduleFile, (json) => json['id'] = 'other-module');
    expectReport(validate(), hasIssue(IssueCode.idMismatch, at: '#/id'));
  });

  test('an unsupported schema version is rejected', () {
    editJson(source, moduleFile, (json) => json['schemaVersion'] = 2);
    expectReport(
      validate(),
      hasIssue(IssueCode.unsupportedSchemaVersion, at: '#/schemaVersion'),
    );
  });

  test('RN-06: the module version must be a positive integer', () {
    editJson(source, moduleFile, (json) => json['version'] = 0);
    expectReport(validate(), hasIssue(IssueCode.invalidVersion));
  });

  test('a date that is not YYYY-MM-DD is rejected', () {
    editJson(source, lesson1File, (json) {
      (json['teacherValidation']! as Map<String, Object?>)['validatedOn'] =
          '05/12/2026';
    });
    expectReport(
      validate(),
      hasIssue(IssueCode.invalidDate, at: '#/teacherValidation/validatedOn'),
    );
  });

  test('an impossible date is rejected', () {
    editJson(source, moduleFile, (json) {
      objectAt(listAt(json, 'sources'), 0)['accessedOn'] = '2026-02-30';
    });
    expectReport(validate(), hasIssue(IssueCode.invalidDate));
  });

  group('unique ids', () {
    test('a lesson listed twice is rejected', () {
      editJson(source, moduleFile, (json) {
        json['lessons'] = ['example-lesson-1', 'example-lesson-1'];
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.duplicateId, at: '#/lessons'),
      );
    });

    test('question ids are unique across the whole module', () {
      editJson(source, lesson2File, (json) {
        question(json, 0)['id'] = 'example-q1';
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.duplicateId, at: '$lesson2File#/questions/0/id'),
      );
    });

    test('option ids are unique within a question', () {
      editJson(source, lesson1File, (json) {
        objectAt(listAt(question(json, 0), 'options'), 1)['id'] = 'a';
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.duplicateId, at: '#/questions/0/options/1/id'),
      );
    });

    test('source ids are unique', () {
      editJson(source, moduleFile, (json) {
        final sources = listAt(json, 'sources');
        sources.add(Map<String, Object?>.of(objectAt(sources, 0)));
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.duplicateId, at: '#/sources/1/id'),
      );
    });

    test('the lesson file name must match the lesson id', () {
      editJson(source, lesson1File, (json) => json['id'] = 'example-lesson-9');
      expectReport(validate(), hasIssue(IssueCode.idMismatch, at: lesson1File));
    });
  });

  group('references', () {
    test('RN-09: a paragraph that cites an unknown source is rejected', () {
      editJson(source, lesson1File, (json) {
        objectAt(listAt(json, 'body'), 0)['sourceIds'] = ['missing-source'];
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.unknownReference, at: '#/body/0/sourceIds/0'),
      );
    });

    test('an unknown glossary term is rejected', () {
      editJson(source, lesson1File, (json) {
        objectAt(listAt(json, 'body'), 0)['glossaryIds'] = ['missing-term'];
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.unknownReference, at: '#/body/0/glossaryIds/0'),
      );
    });

    test('an unknown image is rejected', () {
      editJson(source, lesson1File, (json) {
        objectAt(listAt(json, 'body'), 1)['imageId'] = 'missing-image';
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.unknownReference, at: '#/body/1/imageId'),
      );
    });

    test('a listed lesson without a file is rejected', () {
      source.delete(lesson2File);
      expectReport(
        validate(),
        hasIssue(IssueCode.missingFile, at: lesson2File),
      );
    });

    test('a lesson file that is not listed in the module is rejected', () {
      source.writeString(
        '$moduleDir/lessons/forgotten-lesson.json',
        source.readString(lesson2File),
      );
      expectReport(
        validate(),
        hasIssue(IssueCode.unlistedFile, at: 'forgotten-lesson.json'),
      );
    });

    test('a module without lessons is rejected', () {
      editJson(source, moduleFile, (json) => json['lessons'] = <Object?>[]);
      expectReport(validate(), hasIssue(IssueCode.emptyList, at: '#/lessons'));
    });
  });

  test('a module without BNCC skills only warns', () {
    editJson(source, moduleFile, (json) => json['bncc'] = <Object?>[]);
    final report = validate();
    expectReport(report, hasNoErrors());
    expectReport(
      report,
      hasIssue(IssueCode.noBnccSkills, severity: Severity.warning),
    );
  });
}
