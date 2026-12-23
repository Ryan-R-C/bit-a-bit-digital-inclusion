import 'dart:typed_data';

import 'package:content/content.dart';
import 'package:test/test.dart';

import 'helpers.dart';

const grayImage = '$moduleDir/media/example-gray-square.webp';
const audioFile = '$moduleDir/media/example-lesson-1.opus';

void main() {
  late MemorySource source;

  setUp(() => source = loadExample());

  ValidationReport validate() => validateExampleModule(source);

  void editImage(void Function(Map<String, Object?>) edit) => editJson(
    source,
    moduleFile,
    (json) => edit(objectAt(listAt(json, 'images'), 0)),
  );

  /// A file with a valid WebP header followed by [size] - 12 bytes.
  Uint8List webp(int size) => Uint8List(size)
    ..setAll(0, 'RIFF'.codeUnits)
    ..setAll(8, 'WEBP'.codeUnits);

  group('RN-11: images', () {
    test('an image without alternative text is rejected', () {
      editImage((image) => image['alt'] = '');
      expectReport(
        validate(),
        hasIssue(IssueCode.emptyText, at: '#/images/0/alt'),
      );
    });

    test('an image without license is rejected', () {
      editImage((image) => image.remove('license'));
      expectReport(
        validate(),
        hasIssue(IssueCode.missingField, at: '#/images/0/license'),
      );
    });

    test('an image without credit is rejected', () {
      editImage((image) => image.remove('credit'));
      expectReport(
        validate(),
        hasIssue(IssueCode.missingField, at: '#/images/0/credit'),
      );
    });

    test('an image file that does not exist is rejected', () {
      source.delete(grayImage);
      expectReport(validate(), hasIssue(IssueCode.missingFile, at: grayImage));
    });

    test('an image that is not WebP is rejected', () {
      source.writeBytes(grayImage, Uint8List.fromList([0x89, 0x50, 0x4e]));
      expectReport(validate(), hasIssue(IssueCode.imageFormat, at: grayImage));
    });

    test('an image path outside media/ is rejected', () {
      editImage((image) => image['file'] = '../secret.webp');
      expectReport(
        validate(),
        hasIssue(IssueCode.invalidPath, at: '#/images/0/file'),
      );
    });

    test('an image up to 200 KB is accepted', () {
      source.writeBytes(grayImage, webp(maxImageBytes));
      expectReport(validate(), hasNoErrors());
    });

    test('an image above 200 KB is rejected', () {
      source.writeBytes(grayImage, webp(maxImageBytes + 1));
      expectReport(validate(), hasIssue(IssueCode.fileTooLarge, at: grayImage));
    });
  });

  test('RN-09: a paragraph without sources is rejected', () {
    editJson(source, lesson1File, (json) {
      objectAt(listAt(json, 'body'), 0)['sourceIds'] = <Object?>[];
    });
    expectReport(
      validate(),
      hasIssue(IssueCode.emptyList, at: '#/body/0/sourceIds'),
    );
  });

  test('RN-09: a glossary term without sources is rejected', () {
    editJson(source, moduleFile, (json) {
      objectAt(listAt(json, 'glossary'), 0)['sourceIds'] = <Object?>[];
    });
    expectReport(
      validate(),
      hasIssue(IssueCode.emptyList, at: '#/glossary/0/sourceIds'),
    );
  });

  test('a module above 15 MB is rejected', () {
    source.writeBytes(
      '$moduleDir/media/big.bin',
      Uint8List(maxModuleBytes + 1),
    );
    expectReport(validate(), hasIssue(IssueCode.moduleTooLarge));
  });

  test('a media file that nothing uses only warns', () {
    source.writeBytes('$moduleDir/media/unused.webp', webp(100));
    expectReport(
      validate(),
      hasIssue(
        IssueCode.unusedFile,
        severity: Severity.warning,
        at: 'unused.webp',
      ),
    );
  });

  group('RN-13: narration', () {
    test('a ready lesson without audio is rejected', () {
      editJson(source, lesson1File, (json) => json.remove('audio'));
      expectReport(
        validate(),
        hasIssue(
          IssueCode.audioMissing,
          severity: Severity.error,
          at: lesson1File,
        ),
      );
    });

    test('an audio file that does not exist is rejected', () {
      source.delete(audioFile);
      expectReport(validate(), hasIssue(IssueCode.missingFile, at: audioFile));
    });

    test('an audio format that is not supported is rejected', () {
      editJson(source, lesson1File, (json) {
        (json['audio']! as Map<String, Object?>)['file'] = 'media/a.wav';
      });
      source.writeBytes('$moduleDir/media/a.wav', Uint8List(10));
      expectReport(
        validate(),
        hasIssue(IssueCode.audioFormat, at: '#/audio/file'),
      );
    });

    for (final extension in ['ogg', 'mp3', 'm4a']) {
      test('narration in .$extension is rejected: only Opus is used', () {
        editJson(source, lesson1File, (json) {
          (json['audio']! as Map<String, Object?>)['file'] =
              'media/a.$extension';
        });
        source.writeBytes('$moduleDir/media/a.$extension', Uint8List(10));
        expectReport(
          validate(),
          hasIssue(IssueCode.audioFormat, at: '#/audio/file'),
        );
      });
    }

    test('audio above about 32 kbps is rejected', () {
      // 3 seconds at 128 kbps.
      source.writeBytes(audioFile, Uint8List(3 * 128000 ~/ 8));
      expectReport(validate(), hasIssue(IssueCode.audioBitrate, at: audioFile));
    });

    test('the duration must be positive', () {
      editJson(source, lesson1File, (json) {
        (json['audio']! as Map<String, Object?>)['durationSeconds'] = 0;
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.invalidValue, at: '#/audio/durationSeconds'),
      );
    });

    test('a status other than draft or ready is rejected', () {
      editJson(source, lesson1File, (json) => json['status'] = 'done');
      expectReport(
        validate(),
        hasIssue(IssueCode.invalidValue, at: '#/status'),
      );
    });
  });

  group('RN-12: content made with AI needs human review', () {
    void setAi(String file, Map<String, Object?> ai) =>
        editJson(source, file, (json) => json['aiAssistance'] = ai);

    test('ready lesson text without reviewer is rejected', () {
      setAi(lesson1File, {'tool': 'Ferramenta', 'reviewedOn': '2026-12-05'});
      expectReport(
        validate(),
        hasIssue(IssueCode.missingField, at: '#/aiAssistance/reviewedBy'),
      );
    });

    test('ready lesson text with no review at all is rejected', () {
      setAi(lesson1File, {'tool': 'Ferramenta'});
      final report = validate();
      expectReport(
        report,
        hasIssue(IssueCode.missingField, at: '#/aiAssistance/reviewedBy'),
      );
      expectReport(
        report,
        hasIssue(IssueCode.missingField, at: '#/aiAssistance/reviewedOn'),
      );
    });

    test('draft lesson text not reviewed yet only warns', () {
      setAi(lesson2File, {'tool': 'Ferramenta'});
      editJson(source, lesson2File, (json) => json['status'] = 'draft');
      final report = validate();
      expectReport(
        report,
        hasIssue(
          IssueCode.aiNotReviewed,
          severity: Severity.warning,
          at: '$lesson2File#/aiAssistance',
        ),
      );
      expectReport(report, hasNoErrors());
    });

    test('a draft with half a review is rejected', () {
      setAi(lesson2File, {'tool': 'Ferramenta', 'reviewedBy': 'EX'});
      editJson(source, lesson2File, (json) => json['status'] = 'draft');
      expectReport(
        validate(),
        hasIssue(IssueCode.missingField, at: '#/aiAssistance/reviewedOn'),
      );
    });

    test('generated audio without review date is rejected', () {
      editJson(source, lesson1File, (json) {
        (json['audio']! as Map<String, Object?>)['aiAssistance'] = {
          'tool': 'Ferramenta',
          'reviewedBy': 'EX',
        };
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.missingField, at: '#/audio/aiAssistance/reviewedOn'),
      );
    });

    test('generated audio of a draft not reviewed yet only warns', () {
      editJson(source, lesson1File, (json) {
        json['status'] = 'draft';
        (json['audio']! as Map<String, Object?>)['aiAssistance'] = {
          'tool': 'Ferramenta',
        };
      });
      final report = validate();
      expectReport(
        report,
        hasIssue(
          IssueCode.aiNotReviewed,
          severity: Severity.warning,
          at: '#/audio/aiAssistance',
        ),
      );
      expectReport(report, hasNoErrors());
    });
  });

  group('RN-10: teacher validation', () {
    test('a validated lesson is not flagged', () {
      expect(
        validate().issues.where(
          (issue) =>
              issue.code == IssueCode.notValidatedByTeacher &&
              issue.location.contains('example-lesson-1'),
        ),
        isEmpty,
      );
    });

    test('the validator name keeps to a short name or initials', () {
      editJson(source, lesson1File, (json) {
        (json['teacherValidation']! as Map<String, Object?>)['validatedBy'] =
            'Nome muito longo de professor com sobrenome e e-mail@escola';
      });
      expectReport(
        validate(),
        hasIssue(IssueCode.textTooLong, at: '#/teacherValidation/validatedBy'),
      );
    });
  });
}
