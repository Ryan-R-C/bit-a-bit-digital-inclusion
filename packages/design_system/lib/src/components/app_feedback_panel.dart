import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';

/// Kinds of [AppFeedbackPanel].
enum AppFeedbackPanelKind {
  /// The answer is right.
  correct,

  /// The answer is not right yet.
  notYet,
}

/// Feedback after confirming an answer: icon, a title in words ("Certo" or
/// "Ainda não") and a message. Screen readers announce it as a live region.
class AppFeedbackPanel extends StatelessWidget {
  /// Creates an [AppFeedbackPanel].
  const AppFeedbackPanel({
    required this.kind,
    required this.message,
    this.title,
    super.key,
  });

  /// Right or not yet.
  final AppFeedbackPanelKind kind;

  /// Explanation from the lesson content.
  final String message;

  /// Title; defaults to "Certo" or "Ainda não".
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = AppColors.of(context);
    final correct = kind == AppFeedbackPanelKind.correct;
    final background = correct
        ? colors.successContainer
        : colors.notYetContainer;
    final foreground = correct
        ? colors.onSuccessContainer
        : colors.onNotYetContainer;
    final border = correct ? colors.success : colors.notYet;
    final heading = title ?? (correct ? 'Certo' : 'Ainda não');

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border, width: BorderWidthTokens.selected),
          borderRadius: const BorderRadius.all(
            Radius.circular(RadiusTokens.lg),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(SpaceTokens.md),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                correct ? Icons.check_circle : Icons.replay,
                size: SizeTokens.iconLarge,
                color: foreground,
              ),
              const SizedBox(width: SpaceTokens.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        heading,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: foreground,
                        ),
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.xxs),
                    Text(
                      message,
                      style: theme.textTheme.bodyMedium?.copyWith(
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
