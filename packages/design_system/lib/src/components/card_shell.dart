import 'package:material_ui/material_ui.dart';

import '../generated/tokens.g.dart';
import 'focus_ring.dart';

/// Shared shell of the module and lesson cards: 72 dp minimum height that
/// grows with the text, 16 dp corners, one semantics node and the focus ring.
class CardShell extends StatelessWidget {
  /// Creates a [CardShell].
  const CardShell({
    required this.background,
    required this.border,
    required this.onTap,
    required this.child,
    this.focusNode,
    super.key,
  });

  /// Fill color.
  final Color background;

  /// Border color (1 dp).
  final Color border;

  /// Called on tap; null makes the card read-only.
  final VoidCallback? onTap;

  /// Optional external focus node.
  final FocusNode? focusNode;

  /// Card content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const shapeRadius = BorderRadius.all(Radius.circular(RadiusTokens.lg));
    final shape = RoundedRectangleBorder(
      borderRadius: shapeRadius,
      side: BorderSide(color: border, width: BorderWidthTokens.standard),
    );
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: AppFocusable(
          radius: RadiusTokens.lg,
          focusNode: focusNode,
          builder: (context, node) => Material(
            color: background,
            shape: shape,
            child: InkWell(
              focusNode: node,
              canRequestFocus: onTap != null,
              onTap: onTap,
              customBorder: shape,
              focusColor: const Color(0x00000000),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SizeTokens.lessonCard,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(SpaceTokens.md),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
