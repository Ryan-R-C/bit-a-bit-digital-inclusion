import 'dart:convert';

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:test/test.dart';

void main() {
  final progress = StudentProgress(
    lessons: [
      LessonProgress(
        moduleId: 'history',
        lessonId: 'l1',
        best: LessonScore(correctCount: 5, questionCount: 5),
        completed: true,
        narrationCompleted: true,
        maxCorrectCount: 8,
      ),
      const LessonProgress(moduleId: 'history', lessonId: 'l2'),
    ],
    keptMedals: {
      const ModuleCompletedMedal('history'),
      const PerfectLessonMedal(),
      const FullNarrationMedal(),
    },
  );

  test('RN-34 progress survives a round trip through JSON', () {
    final json = jsonEncode(encodeProgress(progress));

    expect(decodeProgress(jsonDecode(json)), progress);
  });

  test('RN-28 the most right answers ever is kept', () {
    final decoded = decodeProgress(encodeProgress(progress));

    expect(decoded.lesson('history', 'l1').maxCorrectCount, 8);
  });

  test('empty progress round trips', () {
    expect(
      decodeProgress(encodeProgress(StudentProgress.empty)),
      StudentProgress.empty,
    );
  });

  for (final (name, json) in <(String, Object?)>[
    ('not an object', <Object?>[]),
    ('an unknown schema version', {'schemaVersion': 2}),
    (
      'an unknown medal',
      {
        'schemaVersion': 1,
        'lessons': <Object?>[],
        'keptMedals': [
          {'type': 'coins'},
        ],
      },
    ),
    (
      'an impossible score',
      {
        'schemaVersion': 1,
        'lessons': [
          {
            'moduleId': 'm',
            'lessonId': 'l',
            'best': {'correctCount': 6, 'questionCount': 5},
            'completed': true,
            'narrationCompleted': false,
            'maxCorrectCount': 6,
          },
        ],
        'keptMedals': <Object?>[],
      },
    ),
  ]) {
    test('rejects $name', () {
      expect(() => decodeProgress(json), throwsFormatException);
    });
  }
}
