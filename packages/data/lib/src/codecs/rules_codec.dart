import 'package:domain/domain.dart';

import 'json_reader.dart';

/// Reads `rules.json` (RN-22, RN-28 and RN-29). Throws [FormatException].
GameRules decodeRules(String text) {
  final json = JsonReader(decodeObject(text))..checkSchemaVersion();
  return guard(
    () => GameRules.checked(
      passingPercent: json.integer('passingPercent'),
      pointsPerCompletedLesson: json.integer('pointsPerCompletedLesson'),
      pointsPerCorrectAnswer: json.integer('pointsPerCorrectAnswer'),
      pointsPerLevel: json.integer('pointsPerLevel'),
    ),
  );
}
