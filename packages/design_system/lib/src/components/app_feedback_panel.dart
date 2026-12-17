import 'package:design_system/app_colors.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Kinds of an [AppFeedbackPanel].
enum AppFeedbackPanelKind { correct, notYet }

/// The panel shown after an answer: green "Certo" or orange "Ainda não",
/// both with a 32 dp icon and the state said in a word, so color is never
/// the only signal.
///
/// 16 dp radius, `successContainer`/`errorContainer` background, 2 dp
/// border, title in the `title` token style on the *-on-container color.
/// Announced live to screen readers as "Certo. <message>" /
/// "Ainda não. <message>"; the visible texts are excluded from the
/// semantics tree so nothing is read twice.
class AppFeedbackPanel extends StatelessWidget {
  /// Creates an [AppFeedbackPanel].
  const AppFeedbackPanel({
    required this.kind,
    required this.message,
    this.title,
    super.key,
  });

  /// Which feedback this is.
  final AppFeedbackPanelKind kind;

  /// The message body.
  final String message;

  /// Optional title override; defaults to `Certo` / `Ainda não`.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppColors.of(context);

    final bool correct = kind == AppFeedbackPanelKind.correct;
    final Color bg = correct ? ext.successContainer : ext.errorContainer;
    final Color fg = correct ? ext.onSuccessContainer : ext.onErrorContainer;
    final Color borderColor = correct ? ext.success : ext.error;
    final IconData icon = correct ? Icons.check_circle : Icons.refresh;
    final String resolvedTitle = title ?? (correct ? 'Certo' : 'Ainda não');
    final String semanticsLabel = correct
        ? 'Certo. $message'
        : 'Ainda não. $message';

    return Semantics(
      container: true,
      liveRegion: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(SpaceTokens.md),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(
              color: borderColor,
              width: BorderWidthTokens.selected,
            ),
            borderRadius: BorderRadius.circular(RadiusTokens.lg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: SizeTokens.iconLarge, color: fg),
              const SizedBox(width: SpaceTokens.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      resolvedTitle,
                      style: theme.textTheme.titleMedium?.copyWith(color: fg),
                    ),
                    Text(
                      message,
                      softWrap: true,
                      style: theme.textTheme.bodyMedium?.copyWith(color: fg),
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
