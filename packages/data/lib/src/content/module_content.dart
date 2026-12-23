import 'dart:typed_data';

/// What the student reads in a downloaded module: titles, lesson text,
/// glossary, images and the text of each question.
///
/// The rules (correct answers, order of lessons) stay in the domain
/// `Module`; this is only the text and media shown on screen, read from the
/// same files (CLAUDE.md, rule 4: content is data).
final class ModuleContent {
  ModuleContent({
    required this.id,
    required this.title,
    required this.description,
    required List<LessonContent> lessons,
    required Map<String, GlossaryEntry> glossary,
    required Map<String, ContentImage> images,
  }) : lessons = List.unmodifiable(lessons),
       glossary = Map.unmodifiable(glossary),
       images = Map.unmodifiable(images);

  final String id;
  final String title;
  final String description;

  /// In the order of `module.json`.
  final List<LessonContent> lessons;
  final Map<String, GlossaryEntry> glossary;
  final Map<String, ContentImage> images;

  LessonContent? lesson(String lessonId) {
    for (final lesson in lessons) {
      if (lesson.id == lessonId) return lesson;
    }
    return null;
  }
}

final class LessonContent {
  LessonContent({
    required this.id,
    required this.title,
    required List<ContentBlock> body,
    required List<ContentBlock> simplifiedBody,
    required Map<String, QuestionContent> questions,
    this.audio,
  }) : body = List.unmodifiable(body),
       simplifiedBody = List.unmodifiable(simplifiedBody),
       questions = Map.unmodifiable(questions);

  final String id;
  final String title;
  final List<ContentBlock> body;

  /// Empty when the lesson has no simplified text.
  final List<ContentBlock> simplifiedBody;

  /// By question id.
  final Map<String, QuestionContent> questions;

  /// The narration (RN-13), or null while the lesson has none.
  final LessonAudio? audio;
}

/// The narration of a lesson: an Opus file of the module, mono at 32 kbps.
final class LessonAudio {
  const LessonAudio({required this.file, required this.duration});

  /// Path inside the module, such as `media/eniac.opus`.
  final String file;

  final Duration duration;
}

sealed class ContentBlock {
  const ContentBlock();
}

final class ParagraphBlock extends ContentBlock {
  const ParagraphBlock({required this.text, this.glossaryIds = const []});

  final String text;

  /// Glossary terms the paragraph uses, in the order of the file.
  final List<String> glossaryIds;
}

final class ImageBlock extends ContentBlock {
  const ImageBlock(this.imageId);

  final String imageId;
}

final class GlossaryEntry {
  const GlossaryEntry({
    required this.id,
    required this.term,
    required this.definition,
  });

  final String id;
  final String term;
  final String definition;
}

final class ContentImage {
  const ContentImage({
    required this.id,
    required this.file,
    required this.alt,
    required this.credit,
    required this.license,
  });

  final String id;

  /// Path inside the module, such as `media/first-imp.webp`.
  final String file;

  /// Text alternative read by screen readers (always present).
  final String alt;
  final String credit;
  final String license;
}

/// The text of a question. Options are by option id: [optionTexts] for
/// text options, [optionImageIds] for image options.
final class QuestionContent {
  QuestionContent({
    required this.id,
    required this.prompt,
    Map<String, String> optionTexts = const {},
    Map<String, String> optionImageIds = const {},
  }) : optionTexts = Map.unmodifiable(optionTexts),
       optionImageIds = Map.unmodifiable(optionImageIds);

  final String id;
  final String prompt;
  final Map<String, String> optionTexts;
  final Map<String, String> optionImageIds;
}

/// Reads the content of downloaded modules, without network (RN-33).
abstract interface class ModuleContentRepository {
  /// Null when the module is not downloaded.
  Future<ModuleContent?> content(String moduleId);

  /// The bytes of an image of a downloaded module, or null.
  Future<Uint8List?> imageBytes(String moduleId, String imageId);
}

/// Finds the narration file of a downloaded lesson, without network.
abstract interface class NarrationRepository {
  /// The [BlobStore] key of the narration of a lesson, or null when the
  /// module is not downloaded, the lesson has no narration or its file is
  /// missing.
  Future<String?> narrationKey(String moduleId, String lessonId);
}
