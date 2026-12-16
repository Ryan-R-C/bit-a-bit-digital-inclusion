import 'package:design_system/app_colors.dart';
import 'package:design_system/src/generated/tokens.g.dart';
import 'package:material_ui/material_ui.dart';

/// Linear progress bar that always shows the percentage text (or an
/// optional custom label) so the value is readable without color alone.
///
/// The bar itself uses `success` for the fill and `rewardContainer` for the
/// track, both from tokens, with a 12 dp height and a fully rounded track.
/// The percentage text is `onSurfaceVariant` in the `caption` style so it
/// stays readable on any background.
class AppProgressBar extends StatelessWidget {
  /// Creates an [AppProgressBar].
  const AppProgressBar({
    required this.value,
    this.label,
    this.showPercentage = true,
    super.key,
  });

  /// Progress value in [0, 1]. Clamped by [LinearProgressIndicator].
  final double value;

  /// Optional custom label shown right of the bar (e.g. "Carregando").
  final String? label;

  /// Whether to show the percentage (default true).
  final bool showPercentage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final ext = AppColors.of(context);

    final percentText = showPercentage ? '${(value * 100).round()}%' : null;
    final showLabel = label != null || showPercentage;

    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: value,
            minHeight: SizeTokens.progressBar,
            borderRadius: BorderRadius.circular(RadiusTokens.full),
            color: ext.success,
            backgroundColor: ext.rewardContainer,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(width: SpaceTokens.sm),
          Text(
            label ?? percentText!,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
