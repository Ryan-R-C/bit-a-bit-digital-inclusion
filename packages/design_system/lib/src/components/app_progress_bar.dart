import 'package:material_ui/material_ui.dart';

import '../generated/tokens.g.dart';

/// Progress bar that always writes the number next to it (e.g. "40%").
///
/// Screen readers hear the [label] and the percentage once, as one node.
class AppProgressBar extends StatelessWidget {
  /// Creates an [AppProgressBar] for [value] from 0 to 1.
  const AppProgressBar({required this.value, this.label, super.key})
    : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  /// Progress from 0 to 1.
  final double value;

  /// What is measured (e.g. "Progresso do módulo"); shown above the bar.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final percent = '${(value * 100).round()}%';
    final textStyle = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Semantics(
      container: true,
      label: label,
      value: percent,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null) ...[
              Text(label!, style: textStyle),
              const SizedBox(height: SpaceTokens.xxs),
            ],
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.all(
                      Radius.circular(RadiusTokens.full),
                    ),
                    child: LinearProgressIndicator(
                      value: value,
                      minHeight: SizeTokens.progressBar,
                      color: scheme.primary,
                      backgroundColor: scheme.surfaceContainerHigh,
                    ),
                  ),
                ),
                const SizedBox(width: SpaceTokens.sm),
                Text(
                  percent,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: scheme.onSurface,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
