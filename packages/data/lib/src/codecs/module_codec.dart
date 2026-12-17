import 'package:domain/domain.dart';

import 'json_reader.dart';

/// Builds the domain [Module] from `module.json` and the lesson files,
/// which [readFile] returns by path from the module directory. Only what
/// the rules use is read; the text, images and audio are for the screens.
/// Throws [FormatException].
Module decodeModule(String moduleJson, String Function(String path) readFile) {
  final module = JsonReader(decodeObject(moduleJson))..checkSchemaVersion();
  return guard(
    () => Module(
      id: module.string('id'),
      lessons: [
        for (final lessonId in module.strings('lessons'))
          _lesson(JsonReader(decodeObject(readFile('lessons/$lessonId.json')))),
      ],
    ),
  );
}

Lesson _lesson(JsonReader lesson) => Lesson(
      id: lesson.string('id'),
      questions: [
        for (final question in lesson.objects('questions')) _question(question),
      ],
    );

Question _question(JsonReader question) {
  final type = question.string('type');
  return switch (type) {
    'singleChoiceText' || 'singleChoiceImage' => SingleChoiceQuestion(
        id: question.string('id'),
        type: type == 'singleChoiceText'
            ? QuestionType.singleChoiceText
            : QuestionType.singleChoiceImage,
        options: [
          for (final option in question.objects('options'))
            ChoiceOption(
              id: option.string('id'),
              isCorrect: option.boolean('isCorrect'),
            ),
        ],
        explanation: question.string('explanation'),
      ),
    'buildAnswer' => BuildAnswerQuestion(
        id: question.string('id'),
        words: question.strings('words'),
        answer: question.strings('answer'),
        explanation: question.string('explanation'),
      ),
    _ => throw FormatException('Unknown question type "$type".'),
  };
}
