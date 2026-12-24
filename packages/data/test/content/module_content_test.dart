import 'dart:convert';
import 'dart:io';

import 'package:data/data.dart';
import 'package:sembast/sembast_memory.dart';
import 'package:test/test.dart';

const _modules = '../../content/modules';

String _read(String moduleId, String path) =>
    File('$_modules/$moduleId/$path').readAsStringSync();

ModuleContent _decodeReal(String moduleId) => decodeModuleContent(
  _read(moduleId, 'module.json'),
  (path) => _read(moduleId, path),
);

String _module({Object? glossary = const [], Object? images = const []}) =>
    jsonEncode({
      'schemaVersion': 1,
      'id': 'm',
      'title': 'T',
      'description': 'D',
      'glossary': glossary,
      'images': images,
      'lessons': ['l'],
    });

String _lesson(Map<String, Object?> extra) => jsonEncode({
  'id': 'l',
  'title': 'Lesson',
  'body': <Object?>[],
  'questions': <Object?>[],
  ...extra,
});

ModuleContent _decode(String module, String lesson) =>
    decodeModuleContent(module, (_) => lesson);

void main() {
  group('decodeModuleContent', () {
    test('reads a real module', () {
      final content = _decodeReal('historia-da-computacao');
      expect(content.id, 'historia-da-computacao');
      expect(content.title, 'História da Computação');
      expect(content.description, isNotEmpty);
      expect(content.lessons.map((l) => l.id), [
        'eniac',
        'programadoras-do-eniac',
        'computador-pessoal',
      ]);
      expect(content.glossary['valvula']!.term, 'Válvula');
      expect(content.glossary['valvula']!.definition, isNotEmpty);
      final image = content.images['eniac-changing-a-tube']!;
      expect(image.file, 'media/eniac-changing-a-tube.webp');
      expect(image.alt, startsWith('Foto antiga'));
      expect(image.credit, isNotEmpty);
      expect(image.license, isNotEmpty);
    });

    test('reads blocks and the text and image options of a lesson', () {
      final lesson = _decodeReal('historia-da-computacao')
          .lesson('computador-pessoal')!;
      expect(lesson.title, 'Do laboratório para casa: o computador pessoal');
      final paragraph = lesson.body.first as ParagraphBlock;
      expect(paragraph.glossaryIds, ['computador-pessoal']);
      expect(lesson.body.whereType<ImageBlock>().single.imageId, isNotEmpty);
      expect(lesson.simplifiedBody, isNotEmpty);

      final text = lesson.questions['pc-institute']!;
      expect(text.optionTexts['a'], 'SRI');
      expect(text.optionImageIds, isEmpty);
      final image = lesson.questions['pc-mouse-image']!;
      expect(image.optionImageIds['b'], 'sri-first-mouse-prototype');
      expect(image.optionTexts, isEmpty);
      final build = lesson.questions['pc-brazil']!;
      expect(build.prompt, startsWith('Monte'));
      expect(build.optionTexts, isEmpty);
    });

    test('every module of the repository decodes', () {
      for (final dir in Directory(_modules).listSync().whereType<Directory>()) {
        final id = dir.uri.pathSegments.where((s) => s.isNotEmpty).last;
        expect(() => _decodeReal(id), returnsNormally, reason: id);
      }
    });

    test('a lesson without simplified body or glossary ids', () {
      final content = _decode(
        _module(),
        _lesson({
          'body': [
            {'type': 'paragraph', 'text': 'x'},
          ],
        }),
      );
      final lesson = content.lessons.single;
      expect(lesson.simplifiedBody, isEmpty);
      expect((lesson.body.single as ParagraphBlock).glossaryIds, isEmpty);
    });

    test('reads the narration of a lesson', () {
      final lesson = _decode(
        _module(),
        _lesson({
          'audio': {'file': 'media/l.mp3', 'durationSeconds': 42},
        }),
      ).lessons.single;
      expect(lesson.audio!.file, 'media/l.mp3');
      expect(lesson.audio!.duration, const Duration(seconds: 42));
    });

    test('a lesson without narration has no audio', () {
      expect(_decode(_module(), _lesson({})).lessons.single.audio, isNull);
    });

    test('malformed JSON is a FormatException', () {
      expect(
        () => decodeModuleContent('{', (_) => ''),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => decodeModuleContent('[]', (_) => ''),
        throwsA(isA<FormatException>()),
      );
    });

    test('unsupported schema version', () {
      final module = _module().replaceFirst(
        '"schemaVersion":1',
        '"schemaVersion":9',
      );
      expect(
        () => _decode(module, _lesson({})),
        throwsA(isA<FormatException>()),
      );
    });

    test('missing and mistyped fields', () {
      expect(
        () => _decode(_module().replaceFirst('"title":"T",', ''), _lesson({})),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('title'),
          ),
        ),
      );
      expect(
        () => _decode(
          _module(
            glossary: [
              {'id': 'a'},
            ],
          ),
          _lesson({}),
        ),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => _decode(_module(), _lesson({'body': 'x'})),
        throwsA(isA<FormatException>()),
      );
    });

    test('unknown block type', () {
      expect(
        () => _decode(
          _module(),
          _lesson({
            'body': [
              {'type': 'video'},
            ],
          }),
        ),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('LocalModuleContentRepository', () {
    late MemoryBlobStore blobs;
    late ModuleIndex index;
    late LocalModuleContentRepository repository;
    const id = 'historia-da-computacao';

    /// Copies the real module from `content/`; without [withMedia], none of
    /// its `media/` files (images and narration).
    Future<void> install(int version, {bool withMedia = true}) async {
      final root = Directory('$_modules/$id');
      for (final file in root.listSync(recursive: true).whereType<File>()) {
        final path = file.path
            .substring(root.path.length + 1)
            .replaceAll(Platform.pathSeparator, '/');
        if (!withMedia && path.startsWith('media/')) continue;
        await blobs.append(blobKey(id, version, path), file.readAsBytesSync());
      }
      await index.install(
        CatalogEntry(
          id: id,
          title: 'História da Computação',
          version: version,
          sizeBytes: 0,
          files: const [],
        ),
      );
    }

    setUp(() async {
      blobs = MemoryBlobStore();
      index = ModuleIndex(await newDatabaseFactoryMemory().openDatabase('c'));
      repository = LocalModuleContentRepository(index: index, blobs: blobs);
    });

    test('a module that is not downloaded is null', () async {
      expect(await repository.content(id), isNull);
      expect(await repository.imageBytes(id, 'eniac-changing-a-tube'), isNull);
    });

    test('reads the content and the image bytes', () async {
      await install(1);
      final content = (await repository.content(id))!;
      expect(content.title, 'História da Computação');
      final bytes = (await repository.imageBytes(id, 'eniac-changing-a-tube'))!;
      expect(
        bytes,
        File('$_modules/$id/media/eniac-changing-a-tube.webp')
            .readAsBytesSync(),
      );
    });

    test('an unknown image, or a file that is missing, is null', () async {
      await install(1, withMedia: false);
      expect(await repository.imageBytes(id, 'nope'), isNull);
      expect(await repository.imageBytes(id, 'eniac-changing-a-tube'), isNull);
    });

    test('a missing lesson file is a FormatException', () async {
      await install(1);
      await blobs.delete(blobKey(id, 1, 'lessons/eniac.json'));
      await expectLater(
        repository.content(id),
        throwsA(isA<FormatException>()),
      );
    });

    /// Gives the lesson `eniac` of [version] a narration in [file], or none
    /// when [file] is null, whatever the real lesson has.
    Future<void> setNarration(int version, String? file) async {
      final key = blobKey(id, version, 'lessons/eniac.json');
      final lesson = jsonDecode(
        utf8.decode((await blobs.read(key))!),
      ) as Map<String, Object?>;
      if (file == null) {
        lesson.remove('audio');
      } else {
        lesson['audio'] = {'file': file, 'durationSeconds': 3};
      }
      await blobs.delete(key);
      await blobs.append(key, utf8.encode(jsonEncode(lesson)));
    }

    test('the narration key of a downloaded lesson', () async {
      await install(1, withMedia: false);
      await setNarration(1, 'media/eniac.mp3');
      await blobs.append(blobKey(id, 1, 'media/eniac.mp3'), [1, 2, 3]);

      expect(
        await repository.narrationKey(id, 'eniac'),
        blobKey(id, 1, 'media/eniac.mp3'),
      );
    });

    test('no narration key without the module, the lesson, the audio or '
        'its file', () async {
      expect(await repository.narrationKey(id, 'eniac'), isNull);
      await install(1, withMedia: false);
      await setNarration(1, null);
      expect(await repository.narrationKey(id, 'eniac'), isNull);
      expect(await repository.narrationKey(id, 'nope'), isNull);
      // A new version, so the cached content of version 1 is not used. The
      // lesson names a narration, but its file was not downloaded.
      await install(2, withMedia: false);
      await setNarration(2, 'media/eniac.mp3');
      expect(await repository.narrationKey(id, 'eniac'), isNull);
    });

    test('caches by id and version', () async {
      await install(1);
      final first = await repository.content(id);
      expect(identical(await repository.content(id), first), isTrue);
      await install(2);
      final second = await repository.content(id);
      expect(identical(second, first), isFalse);
    });
  });
}
