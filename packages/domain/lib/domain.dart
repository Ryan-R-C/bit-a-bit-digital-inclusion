/// Business rules of the app in pure Dart: lessons, challenges, progress,
/// gamification and classroom.
///
/// Each rule is tested and named after its RN in `docs/regras-de-negocio.md`.
/// This library must never import Flutter.
library;

export 'src/challenges/answer.dart';
export 'src/challenges/attempt.dart';
export 'src/challenges/grading.dart';
export 'src/challenges/question.dart';
export 'src/classroom/class_code.dart';
export 'src/classroom/classroom.dart';
export 'src/classroom/compose_accents.dart';
export 'src/classroom/nickname.dart';
export 'src/gamification/medals.dart';
export 'src/gamification/points.dart';
export 'src/lessons/lesson.dart';
export 'src/ports/repositories.dart';
export 'src/progress/completion.dart';
export 'src/progress/lesson_progress.dart';
export 'src/progress/lesson_score.dart';
export 'src/progress/progress_sync.dart';
export 'src/progress/student_progress.dart';
export 'src/rules/game_rules.dart';
