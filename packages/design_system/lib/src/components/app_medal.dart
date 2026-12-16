import 'package:design_system/app_colors.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Kinds of an [AppMedal].
enum MedalKind {
  /// "Módulo concluído"
  moduleCompleted,

  /// "Lição com 100%"
  lessonPerfect,

  /// "Narração"
  narration,
}

/// Whether the medal has been earned.
enum MedalState { earned, locked }

/// Pill-shaped medal (full radius), earned or locked.
///
/// Earned: `rewardContainer` bg, `reward` 2 dp border, `emoji_events` 32
/// in `reward`, text `onRewardContainer`. Locked: `surfaceContainer` bg,
/// `onSurfaceVariant` text, `lock_outline`.
///
/// Semantics: "Medalha: Módulo concluído. Conquistada." / "… A conquistar."
class AppMedal extends StatelessWidget {
  /// Creates an [AppMedal].
  const AppMedal({
    required this.kind,
    required this.state,
    this.description,
    super.key,
  });

  /// Which medal this is.
  final MedalKind kind;

  /// Whether it has been earned.
  final MedalState state;

  /// Optional description below the name.
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppColors.of(context);

    final earned = state == MedalState.earned;

    final (String name, String ptBrSuffix) = switch (kind) {
      MedalKind.moduleCompleted => ('Módulo concluído', earned ? ' Conquistada.' : ' A conquistar.'),
      MedalKind.lessonPerfect => ('Lição com 100%', earned ? ' Conquistada.' : ' A conquistar.'),
      MedalKind.narration => ('Narração', earned ? ' Conquistada.' : ' A conquistar.'),
    };

    final Color bg = earned ? ext.rewardContainer : theme.colorScheme.surfaceContainer;
    final Color fg = earned ? ext.onRewardContainer : theme.colorScheme.onSurfaceVariant;
    final Color borderColor = earned ? ext.reward : Colors.transparent;
    final IconData icon = earned ? Icons.emoji_events : Icons.lock_outline;
    final Color iconColor = earned ? ext.reward : theme.colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SpaceTokens.md,
        vertical: SpaceTokens.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: borderColor, width: BorderWidthTokens.selected),
        borderRadius: BorderRadius.circular(RadiusTokens.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(child: Icon(icon, size: SizeTokens.icon, color: iconColor)),
          const SizedBox(width: SpaceTokens.xs),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(name, style: theme.textTheme.labelLarge?.copyWith(color: fg)),
                if (description != null)
                  Text(
                    description!,
                    style: theme.textTheme.bodySmall?.copyWith(color: fg),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
