import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  test('the example module has no errors', () {
    expectReport(validateExampleModule(loadExample()), hasNoErrors());
  });

  test('the example content (catalog and modules) has no errors', () {
    expectReport(validateContent(loadExample()), hasNoErrors());
  });

  test('the example content on disk has no errors', () {
    expectReport(validateContent(DirectorySource(fixtureRoot)), hasNoErrors());
  });

  test('RN-13: a draft lesson without audio only warns', () {
    final source = loadExample();
    editJson(source, lesson2File, (json) {
      json
        ..['status'] = 'draft'
        ..remove('audio');
    });
    expectReport(
      validateExampleModule(source),
      hasIssue(
        IssueCode.audioMissing,
        severity: Severity.warning,
        at: 'example-lesson-2',
      ),
    );
  });

  test('RN-10: a lesson not yet validated by a teacher is flagged', () {
    expectReport(
      validateExampleModule(loadExample()),
      hasIssue(
        IssueCode.notValidatedByTeacher,
        severity: Severity.warning,
        at: 'example-lesson-2',
      ),
    );
  });
}
