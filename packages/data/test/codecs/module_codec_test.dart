import 'dart:convert';

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

import '../fixtures.dart';

void main() {
  final files = loadExampleContent();
  String read(String path) =>
      utf8.decode(files['modules/example-module/$path']!);

  test('RN-05 reads the lessons in order with their questions', () {
    final module = decodeModule(read('module.json'), read);

    expect(module.id, 'example-module');
    expect(module.lessons.map((lesson) => lesson.id), [
      'example-lesson-1',
      'example-lesson-2',
    ]);
    final questions = module.lessons.first.questions;
    expect(questions.map((question) => question.type), [
      QuestionType.singleChoiceText,
      QuestionType.singleChoiceImage,
      QuestionType.buildAnswer,
    ]);
    expect((questions.last as BuildAnswerQuestion).answer, [
      'frase',
      'de',
      'exemplo',
    ]);
  });

  test('a whole lesson of the example can be played', () {
    final lesson = decodeModule(read('module.json'), read).lessons.first;
    var attempt = Attempt.start(lesson);
    while (!attempt.isFinished) {
      (attempt, _) = attempt.answer(attempt.currentQuestion!.correctAnswer);
    }

    expect(attempt.result.score.isPerfect, isTrue);
  });

  test('rejects a question type it does not know', () {
    String broken(String path) => path == 'module.json'
        ? read(path)
        : read(path).replaceAll('"buildAnswer"', '"dragAndDrop"');

    expect(
      () => decodeModule(read('module.json'), broken),
      throwsFormatException,
    );
  });
}
