import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late MemorySource source;

  setUp(() => source = loadExample());

  void editRules(void Function(Map<String, Object?>) edit) =>
      editJson(source, rulesFile, edit);

  test('RN-29 the example rules are valid', () {
    expectReport(validateContent(source), hasNoErrors());
  });

  test('missing rules are rejected', () {
    source.delete(rulesFile);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.missingFile, at: rulesFile),
    );
  });

  for (final (field, value) in [
    ('passingPercent', 0),
    ('passingPercent', 101),
    ('pointsPerCompletedLesson', -1),
    ('pointsPerCorrectAnswer', -1),
    ('pointsPerLevel', 0),
  ]) {
    test('RN-22, RN-28 and RN-29 reject $field = $value', () {
      editRules((json) => json[field] = value);
      expectReport(
        validateContent(source),
        hasIssue(IssueCode.invalidValue, at: '$rulesFile#/$field'),
      );
    });
  }

  test('a missing number is rejected', () {
    editRules((json) => json.remove('pointsPerLevel'));
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.missingField, at: '$rulesFile#/pointsPerLevel'),
    );
  });

  test('an unknown field is rejected', () {
    editRules((json) => json['coins'] = 1);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.unknownField, at: '$rulesFile#/coins'),
    );
  });

  test('an unsupported schema version is rejected', () {
    editRules((json) => json['schemaVersion'] = 2);
    expectReport(
      validateContent(source),
      hasIssue(IssueCode.unsupportedSchemaVersion, at: rulesFile),
    );
  });
}
