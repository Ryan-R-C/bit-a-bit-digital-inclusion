import 'package:domain/domain.dart';

import 'json_reader.dart';

/// The progress as JSON, to keep on the device and in the sync queue
/// (RN-34). Only what is stored: points, level and medals are computed.
Map<String, Object?> encodeProgress(StudentProgress progress) => {
      'schemaVersion': supportedSchemaVersion,
      'lessons': [
        for (final lesson in progress.lessons)
          {
            'moduleId': lesson.moduleId,
            'lessonId': lesson.lessonId,
            if (lesson.best case final best?)
              'best': {
                'correctCount': best.correctCount,
                'questionCount': best.questionCount,
              },
            'completed': lesson.completed,
            'narrationCompleted': lesson.narrationCompleted,
            'maxCorrectCount': lesson.maxCorrectCount,
          },
      ],
      'keptMedals': [
        for (final medal in progress.keptMedals)
          switch (medal) {
            ModuleCompletedMedal(:final moduleId) => {
                'type': _moduleCompleted,
                'moduleId': moduleId,
              },
            PerfectLessonMedal() => {'type': _perfectLesson},
            FullNarrationMedal() => {'type': _fullNarration},
          },
      ],
    };

/// Reads what [encodeProgress] wrote. Throws [FormatException].
StudentProgress decodeProgress(Object? json) {
  final reader = JsonReader(asObject(json, 'progress'))..checkSchemaVersion();
  return guard(
    () => StudentProgress(
      lessons: [
        for (final lesson in reader.objects('lessons'))
          LessonProgress(
            moduleId: lesson.string('moduleId'),
            lessonId: lesson.string('lessonId'),
            best: switch (lesson.optionalObject('best')) {
              null => null,
              final best => LessonScore(
                  correctCount: best.integer('correctCount'),
                  questionCount: best.integer('questionCount'),
                ),
            },
            completed: lesson.boolean('completed'),
            narrationCompleted: lesson.boolean('narrationCompleted'),
            maxCorrectCount: lesson.integer('maxCorrectCount'),
          ),
      ],
      keptMedals: {
        for (final medal in reader.objects('keptMedals'))
          switch (medal.string('type')) {
            _moduleCompleted => ModuleCompletedMedal(medal.string('moduleId')),
            _perfectLesson => const PerfectLessonMedal(),
            _fullNarration => const FullNarrationMedal(),
            final type => throw FormatException('Unknown medal "$type".'),
          },
      },
    ),
  );
}

const _moduleCompleted = 'moduleCompleted';
const _perfectLesson = 'perfectLesson';
const _fullNarration = 'fullNarration';
