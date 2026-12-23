import '../codecs/json_reader.dart';
import 'module_content.dart';

/// Builds the [ModuleContent] (text and media shown on screen) from
/// `module.json` and the lesson files, which [readFile] returns by path from
/// the module directory. Throws [FormatException].
ModuleContent decodeModuleContent(
  String moduleJson,
  String Function(String path) readFile,
) {
  final module = JsonReader(decodeObject(moduleJson))..checkSchemaVersion();
  return guard(
    () => ModuleContent(
      id: module.string('id'),
      title: module.string('title'),
      description: module.string('description'),
      glossary: {
        for (final entry in module.objects('glossary'))
          entry.string('id'): GlossaryEntry(
            id: entry.string('id'),
            term: entry.string('term'),
            definition: entry.string('definition'),
          ),
      },
      images: {
        for (final image in module.objects('images'))
          image.string('id'): ContentImage(
            id: image.string('id'),
            file: image.string('file'),
            alt: image.string('alt'),
            credit: image.string('credit'),
            license: image.string('license'),
          ),
      },
      lessons: [
        for (final lessonId in module.strings('lessons'))
          _lesson(JsonReader(decodeObject(readFile('lessons/$lessonId.json')))),
      ],
    ),
  );
}

LessonContent _lesson(JsonReader lesson) => LessonContent(
  id: lesson.string('id'),
  title: lesson.string('title'),
  body: _blocks(lesson, 'body'),
  simplifiedBody: lesson.map.containsKey('simplifiedBody')
      ? _blocks(lesson, 'simplifiedBody')
      : const [],
  questions: {
    for (final question in lesson.objects('questions'))
      question.string('id'): _question(question),
  },
  audio: switch (lesson.optionalObject('audio')) {
    final audio? => _audio(audio),
    null => null,
  },
);

LessonAudio _audio(JsonReader audio) => LessonAudio(
  file: audio.string('file'),
  duration: Duration(seconds: audio.integer('durationSeconds')),
);

List<ContentBlock> _blocks(JsonReader lesson, String key) => [
  for (final block in lesson.objects(key)) _block(block),
];

ContentBlock _block(JsonReader block) {
  final type = block.string('type');
  return switch (type) {
    'paragraph' => ParagraphBlock(
      text: block.string('text'),
      glossaryIds: block.map.containsKey('glossaryIds')
          ? block.strings('glossaryIds')
          : const [],
    ),
    'image' => ImageBlock(block.string('imageId')),
    _ => throw FormatException('Unknown block type "$type".'),
  };
}

QuestionContent _question(JsonReader question) {
  final texts = <String, String>{};
  final images = <String, String>{};
  if (question.map.containsKey('options')) {
    for (final option in question.objects('options')) {
      final id = option.string('id');
      if (option.map.containsKey('imageId')) {
        images[id] = option.string('imageId');
      } else {
        texts[id] = option.string('text');
      }
    }
  }
  return QuestionContent(
    id: question.string('id'),
    prompt: question.string('prompt'),
    optionTexts: texts,
    optionImageIds: images,
  );
}
