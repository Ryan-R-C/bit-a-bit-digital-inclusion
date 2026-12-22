import 'package:path/path.dart' as p;

import 'issue.dart';
import 'json_object.dart';
import 'limits.dart';
import 'source.dart';

const lessonStatuses = {'draft', 'ready'};
const blockTypes = {'paragraph', 'image'};
const questionTypes = {
  'singleChoiceText',
  'singleChoiceImage',
  'buildAnswer',
}; // RN-14

/// Validates the module in [moduleDir] (such as `modules/computer-history`).
ValidationReport validateModule(ContentSource source, String moduleDir) =>
    ValidationReport(checkModule(source, moduleDir).issues);

/// What the catalog needs to know about a checked module.
class ModuleSummary {
  ModuleSummary(
    this.issues, {
    this.version,
    this.title,
    required this.sizeBytes,
    this.lessonStatuses = const {},
  });

  final List<ValidationIssue> issues;
  final int? version;

  /// The `title` of `module.json`, which the catalog repeats.
  final String? title;
  final int sizeBytes;

  /// The status of each lesson, by lesson file path.
  final Map<String, String> lessonStatuses;
}

ModuleSummary checkModule(ContentSource source, String moduleDir) {
  final checker = _ModuleChecker(source, moduleDir);
  checker.run();
  return ModuleSummary(
    checker.issues,
    version: checker.version,
    title: checker.title,
    sizeBytes: checker.sizeBytes,
    lessonStatuses: checker.statusByFile,
  );
}

class _ModuleChecker {
  _ModuleChecker(this.source, this.dir);

  final ContentSource source;
  final String dir;
  final issues = <ValidationIssue>[];

  int? version;
  String? title;
  int sizeBytes = 0;
  final statusByFile = <String, String>{};

  final sourceIds = <String>{};
  final imageIds = <String>{};
  final glossaryIds = <String>{};

  /// Question ids are unique in the whole module.
  final questionIds = <String>{};

  /// Media files referenced by images or audio, from the module directory.
  final usedFiles = <String>{};

  String get moduleFile => '$dir/module.json';

  IssueSink sinkFor(String file) => IssueSink(file, issues);

  void run() {
    final files = source.listFiles(dir);
    sizeBytes = files.fold(0, (sum, file) => sum + source.fileSize(file));
    final sink = sinkFor(moduleFile);

    final module = readObject(moduleFile, 'module');
    if (module == null) return;

    final schemaVersion = module.integer('schemaVersion');
    if (schemaVersion != null && schemaVersion != supportedSchemaVersion) {
      sink.error(
        IssueCode.unsupportedSchemaVersion,
        module.at('schemaVersion'),
        'This validator knows schema version $supportedSchemaVersion, '
        'not $schemaVersion.',
      );
    }
    final id = module.id('id');
    if (id != null && id != p.posix.basename(dir)) {
      sink.error(
        IssueCode.idMismatch,
        module.at('id'),
        'The module id "$id" must match its directory '
        '"${p.posix.basename(dir)}".',
      );
    }
    final version = module.integer('version');
    if (version != null && version < 1) {
      sink.error(
        IssueCode.invalidVersion,
        module.at('version'),
        'The version is an integer from 1 up (RN-06).',
      );
    } else {
      this.version = version;
    }
    module.boolean('isExample', required: false);
    title = module.text('title');
    module.text('description');

    readSources(module);
    readImages(module);
    readGlossary(module);
    readBncc(module);
    for (final credit in module.objects('credits', 'credit', nonEmpty: true)) {
      credit
        ..text('role')
        ..text('name');
    }

    final lessonIds = <String>{};
    for (final (pointer, lessonId) in module.texts('lessons', nonEmpty: true)) {
      if (checkId(sink, pointer, lessonId) == null) continue;
      if (!lessonIds.add(lessonId)) {
        sink.error(
          IssueCode.duplicateId,
          pointer,
          'The lesson "$lessonId" is listed twice.',
        );
        continue;
      }
      readLesson(lessonId);
    }

    checkFiles(files, lessonIds);
    if (sizeBytes > maxModuleBytes) {
      issues.add(
        ValidationIssue(
          Severity.error,
          IssueCode.moduleTooLarge,
          dir,
          'The module has ${_mb(sizeBytes)}; the limit is '
          '${_mb(maxModuleBytes)}.',
        ),
      );
    }
  }

  JsonObject? readObject(String file, String kind) {
    final sink = sinkFor(file);
    if (!source.fileExists(file)) {
      sink.error(IssueCode.missingFile, '', 'The file does not exist.');
      return null;
    }
    final map = parseJsonObject(source.readString(file), sink);
    return map == null ? null : JsonObject(sink, '', map, kind);
  }

  /// Adds the id at [key] to [seen], reporting a duplicate.
  String? uniqueId(JsonObject object, Set<String> seen, {String key = 'id'}) {
    final id = object.id(key);
    if (id == null) return null;
    if (!seen.add(id)) {
      object.sink.error(
        IssueCode.duplicateId,
        object.at(key),
        'The id "$id" is used more than once.',
      );
      return null;
    }
    return id;
  }

  void reference(
    IssueSink sink,
    String pointer,
    String? id,
    Set<String> known,
    String what,
  ) {
    if (id != null && !known.contains(id)) {
      sink.error(
        IssueCode.unknownReference,
        pointer,
        'There is no $what with id "$id" in module.json.',
      );
    }
  }

  void sourceRefs(JsonObject object, {required bool nonEmpty}) {
    for (final (pointer, id) in object.texts(
      'sourceIds',
      required: nonEmpty,
      nonEmpty: nonEmpty,
    )) {
      reference(object.sink, pointer, id, sourceIds, 'source');
    }
  }

  void readSources(JsonObject module) {
    for (final item in module.objects('sources', 'source', nonEmpty: true)) {
      uniqueId(item, sourceIds);
      item
        ..text('title')
        ..url('url')
        ..date('accessedOn', required: false);
    }
  }

  void readImages(JsonObject module) {
    for (final image in module.objects('images', 'image')) {
      uniqueId(image, imageIds);
      image
        ..text('alt')
        ..text('license')
        ..text('credit')
        ..url('sourceUrl');
      final file = mediaPath(image, 'file');
      if (file == null) continue;
      final extension = p.posix.extension(file).toLowerCase();
      if (!imageExtensions.contains(extension)) {
        image.sink.error(
          IssueCode.imageFormat,
          image.at('file'),
          'Images must be WebP (.webp).',
        );
        continue;
      }
      final path = '$dir/$file';
      if (!mediaExists(image.sink, path)) continue;
      final bytes = source.readBytes(path);
      if (!_isWebp(bytes)) {
        issues.add(
          ValidationIssue(
            Severity.error,
            IssueCode.imageFormat,
            path,
            'The file does not have a WebP header.',
          ),
        );
      }
      if (bytes.length > maxImageBytes) {
        issues.add(
          ValidationIssue(
            Severity.error,
            IssueCode.fileTooLarge,
            path,
            'The image has ${bytes.length ~/ 1024} KB; the limit is '
            '${maxImageBytes ~/ 1024} KB.',
          ),
        );
      }
    }
  }

  void readGlossary(JsonObject module) {
    for (final entry in module.objects('glossary', 'glossaryEntry')) {
      uniqueId(entry, glossaryIds);
      entry
        ..text('term')
        ..text('definition');
      sourceRefs(entry, nonEmpty: true); // RN-09
    }
  }

  void readBncc(JsonObject module) {
    final skills = module.objects('bncc', 'bnccSkill');
    if (module.has('bncc') && skills.isEmpty) {
      module.sink.warning(
        IssueCode.noBnccSkills,
        module.at('bncc'),
        'The module does not cite any BNCC skill yet.',
      );
    }
    for (final skill in skills) {
      skill
        ..text('code')
        ..text('description');
      final sourceId = skill.text('sourceId');
      reference(
        skill.sink,
        skill.at('sourceId'),
        sourceId,
        sourceIds,
        'source',
      );
    }
  }

  /// A path inside the module's media/ directory, or null after reporting.
  String? mediaPath(JsonObject object, String key) {
    final file = object.text(key);
    if (file == null) return null;
    final normalized = p.posix.normalize(file);
    if (normalized != file ||
        !file.startsWith('media/') ||
        file.contains('\\')) {
      object.sink.error(
        IssueCode.invalidPath,
        object.at(key),
        'Media files live in the module\'s media/ directory, such as '
        '"media/picture.webp".',
      );
      return null;
    }
    usedFiles.add(file);
    return file;
  }

  bool mediaExists(IssueSink sink, String path) {
    if (source.fileExists(path)) return true;
    issues.add(
      ValidationIssue(
        Severity.error,
        IssueCode.missingFile,
        path,
        'The file referenced by ${sink.file} does not exist.',
      ),
    );
    return false;
  }

  void readLesson(String lessonId) {
    final file = '$dir/lessons/$lessonId.json';
    final lesson = readObject(file, 'lesson');
    if (lesson == null) return;
    final sink = lesson.sink;

    final id = lesson.id('id');
    if (id != null && id != lessonId) {
      sink.error(
        IssueCode.idMismatch,
        lesson.at('id'),
        'The lesson id "$id" must match its file name "$lessonId.json".',
      );
    }
    lesson.text('title');
    final status = lesson.oneOf('status', lessonStatuses);
    if (status != null) statusByFile[file] = status;

    // RN-10: until a teacher validates it, the lesson is "to validate".
    final validation = lesson.object(
      'teacherValidation',
      'teacherValidation',
      required: false,
    );
    if (validation == null) {
      sink.warning(
        IssueCode.notValidatedByTeacher,
        '',
        'The lesson has not been validated by a teacher yet (RN-10).',
      );
    } else {
      validation
        ..text('validatedBy', maxLength: maxValidatorNameLength)
        ..date('validatedOn');
    }
    readAiAssistance(lesson, status);

    readBlocks(lesson, 'body');
    readBlocks(lesson, 'simplifiedBody'); // RN-05
    readAudio(lesson, status);

    final questions = lesson.list('questions', nonEmpty: true) ?? []; // RN-05
    for (var i = 0; i < questions.length; i++) {
      readQuestion(sink, '${lesson.at('questions')}/$i', questions[i]);
    }
  }

  /// RN-12: anything made with AI records who reviewed it and when.
  ///
  /// A draft is not published yet, so it may wait for the review: then it
  /// has no reviewer and no date, and only gets a warning. Only the person
  /// who actually reviewed fills in `reviewedBy` and `reviewedOn`.
  void readAiAssistance(JsonObject owner, String? status) {
    final ai = owner.object('aiAssistance', 'aiAssistance', required: false);
    if (ai == null) return;
    ai.text('tool');
    if (status == 'draft' && !ai.has('reviewedBy') && !ai.has('reviewedOn')) {
      ai.sink.warning(
        IssueCode.aiNotReviewed,
        owner.at('aiAssistance'),
        'Made with AI and not reviewed by a person yet (RN-12). '
        'It cannot be ready before the review.',
      );
      return;
    }
    ai
      ..text('reviewedBy', maxLength: maxValidatorNameLength)
      ..date('reviewedOn');
  }

  void readBlocks(JsonObject lesson, String key) {
    final blocks = lesson.list(key, nonEmpty: true) ?? [];
    for (var i = 0; i < blocks.length; i++) {
      final pointer = '${lesson.at(key)}/$i';
      final untyped = JsonObject.from(lesson.sink, pointer, blocks[i], null);
      final type = untyped?.oneOf('type', blockTypes);
      if (type == null) continue;
      final block = JsonObject(
        lesson.sink,
        pointer,
        untyped!.map,
        '${type}Block',
      );
      if (type == 'paragraph') {
        block.text('text');
        sourceRefs(block, nonEmpty: true); // RN-09
        for (final (ref, id) in block.texts('glossaryIds', required: false)) {
          reference(block.sink, ref, id, glossaryIds, 'glossary term');
        }
      } else {
        final imageId = block.text('imageId');
        reference(block.sink, block.at('imageId'), imageId, imageIds, 'image');
      }
    }
  }

  void readAudio(JsonObject lesson, String? status) {
    final audio = lesson.object('audio', 'audio', required: false);
    if (audio == null) {
      // RN-05 and RN-13; a draft may wait for the narration.
      const message = 'The lesson has no narration audio (RN-13).';
      if (status == 'draft') {
        lesson.sink.warning(IssueCode.audioMissing, '', message);
      } else if (status == 'ready') {
        lesson.sink.error(
          IssueCode.audioMissing,
          '',
          '$message A ready lesson needs it.',
        );
      }
      return;
    }
    readAiAssistance(audio, status);
    final duration = audio.integer('durationSeconds');
    if (duration != null && duration < 1) {
      audio.sink.error(
        IssueCode.invalidValue,
        audio.at('durationSeconds'),
        'The duration is a positive number of seconds.',
      );
    }
    final file = mediaPath(audio, 'file');
    if (file == null) return;
    if (!audioExtensions.contains(p.posix.extension(file).toLowerCase())) {
      audio.sink.error(
        IssueCode.audioFormat,
        audio.at('file'),
        'Narration must be one of: ${audioExtensions.join(', ')}.',
      );
      return;
    }
    final path = '$dir/$file';
    if (!mediaExists(audio.sink, path) || duration == null || duration < 1) {
      return;
    }
    final size = source.fileSize(path);
    final limit =
        (duration * maxAudioBitsPerSecond / 8 * (1 + audioBitrateTolerance))
            .ceil() +
        audioHeaderAllowanceBytes;
    if (size > limit) {
      issues.add(
        ValidationIssue(
          Severity.error,
          IssueCode.audioBitrate,
          path,
          'The narration has ${size ~/ 1024} KB for $duration s, above '
          '${maxAudioBitsPerSecond ~/ 1000} kbps. Encode it in mono at '
          '${maxAudioBitsPerSecond ~/ 1000} kbps.',
        ),
      );
    }
  }

  void readQuestion(IssueSink sink, String pointer, Object? value) {
    final untyped = JsonObject.from(sink, pointer, value, null);
    final type = untyped?.oneOf('type', questionTypes);
    if (type == null) return;
    final question = JsonObject(sink, pointer, untyped!.map, '${type}Question');

    uniqueId(question, questionIds);
    question
      ..text('prompt')
      ..text('explanation'); // RN-19
    sourceRefs(question, nonEmpty: false);

    if (type == 'buildAnswer') {
      readBuildAnswer(question);
    } else {
      readSingleChoice(question, withImage: type == 'singleChoiceImage');
    }
  }

  /// RN-15: at least two options and exactly one correct.
  void readSingleChoice(JsonObject question, {required bool withImage}) {
    final options = question.objects(
      'options',
      withImage ? 'imageOption' : 'textOption',
    );
    if (question.has('options') && options.length < 2) {
      question.sink.error(
        IssueCode.tooFewOptions,
        question.at('options'),
        'A single choice question needs at least two options.',
      );
    }
    final optionIds = <String>{};
    var correct = 0;
    for (final option in options) {
      uniqueId(option, optionIds);
      if (option.boolean('isCorrect') ?? false) correct++;
      if (withImage) {
        final imageId = option.text('imageId');
        reference(
          option.sink,
          option.at('imageId'),
          imageId,
          imageIds,
          'image',
        );
      } else {
        option.text('text');
      }
    }
    if (options.isNotEmpty && correct != 1) {
      question.sink.error(
        IssueCode.correctOptionCount,
        question.at('options'),
        'A single choice question has exactly one correct option '
        '(found $correct) (RN-15).',
      );
    }
  }

  /// RN-16: the answer uses only the available words, each as many times
  /// as it is available. The remaining words are distractors.
  void readBuildAnswer(JsonObject question) {
    final available = <String, int>{};
    for (final (_, word) in question.texts('words', nonEmpty: true)) {
      available[word] = (available[word] ?? 0) + 1;
    }
    for (final (pointer, word) in question.texts('answer', nonEmpty: true)) {
      final left = available[word] ?? 0;
      if (left == 0) {
        question.sink.error(
          IssueCode.answerWordUnavailable,
          pointer,
          'The answer uses "$word" more times than it appears in "words" '
          '(RN-16).',
        );
      } else {
        available[word] = left - 1;
      }
    }
  }

  void checkFiles(List<String> files, Set<String> lessonIds) {
    for (final path in files) {
      final relative = path.substring(dir.length + 1);
      if (relative == 'module.json') continue;
      final String? problem;
      if (relative.startsWith('lessons/')) {
        final name = relative.substring('lessons/'.length);
        problem =
            name.endsWith('.json') &&
                lessonIds.contains(name.substring(0, name.length - 5))
            ? null
            : 'This lesson file is not listed in module.json.';
      } else if (relative.startsWith('media/')) {
        if (!usedFiles.contains(relative)) {
          issues.add(
            ValidationIssue(
              Severity.warning,
              IssueCode.unusedFile,
              path,
              'No image or narration uses this file; it only makes the '
              'download bigger.',
            ),
          );
        }
        problem = null;
      } else {
        problem = 'Module files are module.json, lessons/ and media/.';
      }
      if (problem != null) {
        issues.add(
          ValidationIssue(
            Severity.error,
            IssueCode.unlistedFile,
            path,
            problem,
          ),
        );
      }
    }
  }
}

bool _isWebp(List<int> bytes) =>
    bytes.length >= 12 &&
    String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
    String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP';

String _mb(int bytes) => '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
