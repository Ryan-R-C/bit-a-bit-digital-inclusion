/// The numbers behind completion, points and levels.
///
/// They come from data (`content/rules.json`, loaded in etapa 8), not from
/// code (RN-29). The approved values are 70%, 10 points, 1 point and 50
/// points (RN-22, RN-28 and RN-29).
final class GameRules {
  const GameRules({
    required this.passingPercent,
    required this.pointsPerCompletedLesson,
    required this.pointsPerCorrectAnswer,
    required this.pointsPerLevel,
  })  : assert(passingPercent > 0 && passingPercent <= 100),
        assert(pointsPerCompletedLesson >= 0),
        assert(pointsPerCorrectAnswer >= 0),
        assert(pointsPerLevel > 0);

  /// Validates values that come from a data file, where asserts do not help.
  factory GameRules.checked({
    required int passingPercent,
    required int pointsPerCompletedLesson,
    required int pointsPerCorrectAnswer,
    required int pointsPerLevel,
  }) {
    if (passingPercent <= 0 || passingPercent > 100) {
      throw ArgumentError.value(passingPercent, 'passingPercent', '1 to 100');
    }
    if (pointsPerCompletedLesson < 0) {
      throw ArgumentError.value(
        pointsPerCompletedLesson,
        'pointsPerCompletedLesson',
        'must not be negative',
      );
    }
    if (pointsPerCorrectAnswer < 0) {
      throw ArgumentError.value(
        pointsPerCorrectAnswer,
        'pointsPerCorrectAnswer',
        'must not be negative',
      );
    }
    if (pointsPerLevel <= 0) {
      throw ArgumentError.value(pointsPerLevel, 'pointsPerLevel', 'positive');
    }
    return GameRules(
      passingPercent: passingPercent,
      pointsPerCompletedLesson: pointsPerCompletedLesson,
      pointsPerCorrectAnswer: pointsPerCorrectAnswer,
      pointsPerLevel: pointsPerLevel,
    );
  }

  /// Minimum percentage of right answers that completes a lesson (RN-22).
  final int passingPercent;

  /// Points for a completed lesson (RN-28).
  final int pointsPerCompletedLesson;

  /// Points for each right answer of the best attempt (RN-28).
  final int pointsPerCorrectAnswer;

  /// Points needed to go up one level (RN-29).
  final int pointsPerLevel;
}
