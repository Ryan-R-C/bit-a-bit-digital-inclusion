import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';

/// The three medals of RN-30.
enum MedalKind {
  /// Finished a module.
  moduleCompleted,

  /// 100% in a lesson.
  lessonPerfect,

  /// Listened to a narration.
  narration,
}

/// Whether a medal was earned.
enum MedalState {
  /// Earned.
  earned,

  /// Still to earn.
  locked,
}

/// A medal (RN-30): pill with icon, name and its state in words
/// ("Conquistada" or "A conquistar"), never by color alone.
class AppMedal extends StatelessWidget {
  /// Creates an [AppMedal].
  const AppMedal({
    required this.kind,
    required this.state,
    this.description,
    super.key,
  });

  /// Which medal.
  final MedalKind kind;

  /// Earned or not.
  final MedalState state;

  /// Optional detail (e.g. the module name).
  final String? description;

  /// Visible name of each medal (provisional texts until stage 10).
  static String nameOf(MedalKind kind) => switch (kind) {
    MedalKind.moduleCompleted => 'Módulo concluído',
    MedalKind.lessonPerfect => '100% numa lição',
    MedalKind.narration => 'Narração',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final earned = state == MedalState.earned;
    final background = earned
        ? colors.rewardContainer
        : scheme.surfaceContainer;
    final foreground = earned
        ? colors.onRewardContainer
        : scheme.onSurfaceVariant;
    final border = earned ? colors.reward : scheme.outline;
    final icon = switch (kind) {
      MedalKind.moduleCompleted => Icons.emoji_events,
      MedalKind.lessonPerfect => Icons.star,
      MedalKind.narration => Icons.headphones,
    };

    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border, width: BorderWidthTokens.selected),
          borderRadius: const BorderRadius.all(
            Radius.circular(RadiusTokens.lg),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: SpaceTokens.md,
            vertical: SpaceTokens.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                earned ? icon : Icons.lock_outline,
                size: SizeTokens.iconLarge,
                color: earned ? colors.reward : foreground,
              ),
              const SizedBox(width: SpaceTokens.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      nameOf(kind),
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: foreground,
                      ),
                    ),
                    Text(
                      earned ? 'Conquistada' : 'A conquistar',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground,
                      ),
                    ),
                    if (description != null)
                      Text(
                        description!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: foreground,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
