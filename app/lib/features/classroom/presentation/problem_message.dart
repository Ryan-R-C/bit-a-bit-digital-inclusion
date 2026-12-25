import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Why something did not work: an icon and words, announced by screen
/// readers when it appears.
class ProblemMessage extends StatelessWidget {
  const ProblemMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error),
          const SizedBox(width: SpaceTokens.xs),
          Expanded(child: Text(message, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// An action went well: an icon and words, announced by screen readers.
class DoneMessage extends StatelessWidget {
  const DoneMessage(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, color: theme.colorScheme.primary),
          const SizedBox(width: SpaceTokens.xs),
          Expanded(child: Text(message, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// The request did not reach the server, on either side of the app.
const connectionProblem =
    'Não conseguimos conectar. Confira a internet e tente de novo.';
