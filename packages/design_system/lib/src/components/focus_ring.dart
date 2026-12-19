import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';

/// Gap between a control's edge and its focus ring (Figma: offset 2 dp).
const double focusRingGap = 2;

/// Paints the 3 dp keyboard focus ring in the `focus` token color *outside*
/// [child], 2 dp away from its edge, when [focused] is true.
///
/// The ring is painted, not laid out: a focused control keeps its size and
/// position. Material 3 has no outer focus ring, and its inner overlay reads
/// badly next to 1 to 2 dp borders.
class AppFocusRing extends StatelessWidget {
  /// Wraps [child] with the ring.
  const AppFocusRing({
    required this.focused,
    required this.radius,
    required this.child,
    super.key,
  });

  /// Whether the ring is shown.
  final bool focused;

  /// Corner radius of [child]; the ring is concentric with it.
  final double radius;

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: focused
        ? _RingPainter(color: AppColors.of(context).focus, radius: radius)
        : null,
    child: child,
  );
}

/// Builds a control with a [FocusNode] and shows [AppFocusRing] while that
/// node has focus and the focus came from the keyboard
/// ([FocusManager.highlightMode] is traditional), as Flutter's own controls
/// do. Touching a text field focuses it without the ring.
///
/// The node is only listened to, never attached here, so the control is the
/// single owner of its focus.
class AppFocusable extends StatefulWidget {
  /// Creates an [AppFocusable].
  const AppFocusable({
    required this.radius,
    required this.builder,
    this.focusNode,
    super.key,
  });

  /// Corner radius of the control.
  final double radius;

  /// Builds the control, which must use the given node.
  final Widget Function(BuildContext context, FocusNode focusNode) builder;

  /// External node; an internal one is created when null.
  final FocusNode? focusNode;

  @override
  State<AppFocusable> createState() => _AppFocusableState();
}

class _AppFocusableState extends State<AppFocusable> {
  FocusNode? _ownNode;

  FocusNode get _node => widget.focusNode ?? (_ownNode ??= FocusNode());

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChanged);
  }

  void _onHighlightModeChanged(FocusHighlightMode mode) => setState(() {});

  bool get _keyboardFocus =>
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChanged);
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final node = _node;
    return ListenableBuilder(
      listenable: node,
      builder: (context, child) => AppFocusRing(
        focused: node.hasFocus && _keyboardFocus,
        radius: widget.radius,
        child: child!,
      ),
      child: widget.builder(context, node),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    const width = BorderWidthTokens.focus;
    const outset = focusRingGap + width / 2;
    final rect = (Offset.zero & size).inflate(outset);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius + outset)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      color != oldDelegate.color || radius != oldDelegate.radius;
}
