import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the last finished attempt gave the student: points and medals that
/// were not there before it (RN-28, RN-30). Set by the challenge screen
/// right before the end screen opens.
final class AttemptGain {
  AttemptGain({
    required this.moduleId,
    required this.lessonId,
    required this.pointsGained,
    required this.pointsTotal,
    required this.level,
    required this.newMedals,
  });

  final String moduleId;
  final String lessonId;

  /// Points added by this attempt; 0 when it added nothing.
  final int pointsGained;
  final int pointsTotal;
  final int level;
  final Set<Medal> newMedals;
}

final attemptGainProvider = NotifierProvider<AttemptGainNotifier, AttemptGain?>(
  AttemptGainNotifier.new,
);

class AttemptGainNotifier extends Notifier<AttemptGain?> {
  @override
  AttemptGain? build() => null;

  // ignore: use_setters_to_change_properties
  void set(AttemptGain? gain) => state = gain;
}
