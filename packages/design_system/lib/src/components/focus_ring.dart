import 'package:design_system/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// A focused decoration drawn *outside* a control: a 3 dp ring in the
/// `focus` token color with a 2 dp gap to the element edge. That is the
/// shape of the Figma focus ring (offset 2, outer 3 dp), and it exists
/// because Material 3 has no built-in outer focus ring — the inner
/// highlight an `InkWell` draws at the shape edge reads badly next to a
/// 1–2 dp border.
///
/// The ring is drawn with [DecoratedBox] *around* the child and the child
/// is inset by ring width + gap on every side, so the painted bounds of a
/// focused control do not grow: exchanging a transparent ring for a colored
/// one keeps every child at the same position.
class AppFocusRing extends StatelessWidget {
  /// Wraps [child] so it gets the ring when [focused] is true.
  const AppFocusRing({
    required this.child,
    required this.focused,
    required this.radius,
    super.key,
  });

  /// The control the ring belongs to.
  final Widget child;

  /// Whether the control (or its subtree) currently has focus.
  final bool focused;

  /// Corner radius of the control; the ring is concentric with it.
  final double radius;

  @override
  Widget build(BuildContext context) {
    final focusColor = AppColors.of(context).focus;
    const ringWidth = 3.0; // BorderWidthTokens.focus
    const gap = 2.0;
    final inset = ringWidth + gap;

    return Padding(
      padding: EdgeInsets.all(inset),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: focused ? focusColor : const Color(0x00000000),
            width: ringWidth,
          ),
          borderRadius: BorderRadius.circular(radius + gap),
        ),
        child: Padding(
          padding: const EdgeInsets.all(gap),
          child: child,
        ),
      ),
    );
  }
}

/// Owns the [FocusNode] of an interactive App* component and paints the
/// [AppFocusRing] around it from `Focus.onFocusChange`.
///
/// Stateful because the focus state lives in the widget: value flips on
/// focus change, the ring repaints.
class AppFocusRingWrapper extends StatefulWidget {
  /// Wraps [child] with a shared focus node and the focus ring.
  ///
  /// [child] must be a builder using [focusNode] so the wrapped control
  /// (InkWell/TextField/NavigationBar destination...) reacts to the same
  /// node the ring listens to.
  const AppFocusRingWrapper({
    required this.child,
    required this.radius,
    this.focusNode,
    super.key,
  });

  /// Builds the control with the wrapper's [focusNode].
  final Widget Function(BuildContext context, FocusNode focusNode) child;

  /// Corner radius of the wrapped control.
  final double radius;

  /// Optional external focus node; an internal one is created when null.
  final FocusNode? focusNode;

  @override
  State<AppFocusRingWrapper> createState() => _AppFocusRingWrapperState();
}

class _AppFocusRingWrapperState extends State<AppFocusRingWrapper> {
  FocusNode? _internalNode;
  bool _focused = false;

  FocusNode get _node => widget.focusNode ??= _internalNode ??= FocusNode();

  @override
  void didUpdateWidget(AppFocusRingWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (_focused) _focused = false;
    }
  }

  @override
  void dispose() {
    _internalNode?.dispose();
    super.dispose();
  }

  void _setFocused(bool value) {
    if (_focused == value) return;
    setState(() => _focused = value);
  }

  @override
  Widget build(BuildContext context) {
    final node = _node;
    return Focus(
      focusNode: node,
      onFocusChange: _setFocused,
      child: AppFocusRing(
        focused: _focused,
        radius: widget.radius,
        child: Builder(
          builder: (context) => widget.child(context, node),
        ),
      ),
    );
  }
}
