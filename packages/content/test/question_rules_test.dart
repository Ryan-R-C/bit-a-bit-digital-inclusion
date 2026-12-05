import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  late MemorySource source;

  setUp(() => source = loadExample());

  ValidationReport validate() => validateExampleModule(source);

  void editQuestion(int index, void Function(Map<String, Object?>) edit) =>
      editJson(source, lesson1File, (json) => edit(question(json, index)));

  test('RN-05: a lesson without questions is rejected', () {
    editJson(source, lesson1File, (json) => json['questions'] = <Object?>[]);
    expectReport(validate(), hasIssue(IssueCode.emptyList, at: '#/questions'));
  });

  test('RN-05: a lesson without simplified reading is rejected', () {
    editJson(
      source,
      lesson1File,
      (json) => json['simplifiedBody'] = <Object?>[],
    );
    expectReport(
      validate(),
      hasIssue(IssueCode.emptyList, at: '#/simplifiedBody'),
    );
  });

  test('RN-14: a question type outside the three types is rejected', () {
    editQuestion(0, (q) => q['type'] = 'multipleChoice');
    expectReport(
      validate(),
      hasIssue(IssueCode.invalidValue, at: '#/questions/0/type'),
    );
  });

  group('RN-15: single choice has exactly one correct option', () {
    test('no correct option is rejected', () {
      editQuestion(0, (q) {
        objectAt(listAt(q, 'options'), 0)['isCorrect'] = false;
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.correctOptionCount, at: '#/questions/0/options'),
      );
    });

    test('two correct options are rejected', () {
      editQuestion(1, (q) {
        objectAt(listAt(q, 'options'), 1)['isCorrect'] = true;
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.correctOptionCount, at: '#/questions/1/options'),
      );
    });

    test('a single option is rejected', () {
      editQuestion(0, (q) => listAt(q, 'options').removeLast());
      expectReport(
        validate(),
        hasIssue(IssueCode.tooFewOptions, at: '#/questions/0/options'),
      );
    });

    test('a text option needs text', () {
      editQuestion(0, (q) => objectAt(listAt(q, 'options'), 1)['text'] = ' ');
      expectReport(
        validate(),
        hasIssue(IssueCode.emptyText, at: '#/questions/0/options/1/text'),
      );
    });

    test('an image option needs a known image', () {
      editQuestion(1, (q) {
        objectAt(listAt(q, 'options'), 0)['imageId'] = 'missing-image';
      });
      expectReport(
        validate(),
        hasIssue(
          IssueCode.unknownReference,
          at: '#/questions/1/options/0/imageId',
        ),
      );
    });

    test('a text option inside an image question is rejected', () {
      editQuestion(1, (q) {
        objectAt(listAt(q, 'options'), 0)['text'] = 'texto';
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.unknownField, at: '#/questions/1/options/0/text'),
      );
    });
  });

  group('RN-16: build the answer', () {
    test('an answer word that is not among the words is rejected', () {
      editQuestion(2, (q) => q['answer'] = ['frase', 'de', 'teste']);
      expectReport(
        validate(),
        hasIssue(IssueCode.answerWordUnavailable, at: '#/questions/2/answer/2'),
      );
    });

    test('a word used more times than it is available is rejected', () {
      editQuestion(2, (q) => q['answer'] = ['de', 'de']);
      expectReport(
        validate(),
        hasIssue(IssueCode.answerWordUnavailable, at: '#/questions/2/answer/1'),
      );
    });

    test('a repeated word is fine when it is available twice', () {
      editQuestion(2, (q) {
        q['words'] = ['de', 'de', 'exemplo'];
        q['answer'] = ['de', 'de'];
      });
      expectReport(validate(), hasNoErrors());
    });

    test('an empty answer is rejected', () {
      editQuestion(2, (q) => q['answer'] = <Object?>[]);
      expectReport(
        validate(),
        hasIssue(IssueCode.emptyList, at: '#/questions/2/answer'),
      );
    });

    test('an empty word is rejected', () {
      editQuestion(2, (q) => q['words'] = ['frase', '', 'de', 'exemplo']);
      expectReport(
        validate(),
        hasIssue(IssueCode.emptyText, at: '#/questions/2/words/1'),
      );
    });
  });

  test('RN-19: every question has a non-empty explanation', () {
    editQuestion(2, (q) => q['explanation'] = '   ');
    expectReport(
      validate(),
      hasIssue(IssueCode.emptyText, at: '#/questions/2/explanation'),
    );
  });

  test('RN-19: a question without explanation is rejected', () {
    editQuestion(0, (q) => q.remove('explanation'));
    expectReport(
      validate(),
      hasIssue(IssueCode.missingField, at: '#/questions/0/explanation'),
    );
  });
}
