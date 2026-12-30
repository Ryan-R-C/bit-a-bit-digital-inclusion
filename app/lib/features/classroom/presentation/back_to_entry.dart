import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'session.dart';

/// Closes the screens opened over the shell when the student is taken off
/// the device, so the entry screen is what shows. It sits above the
/// navigator, so it hears it whatever screen is open.
class BackToEntry extends ConsumerWidget {
  const BackToEntry({
    required this.navigatorKey,
    required this.child,
    super.key,
  });

  final GlobalKey<NavigatorState> navigatorKey;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(removedFromClassProvider, (_, removed) {
      if (!removed) return;
      navigatorKey.currentState?.popUntil((route) => route.isFirst);
    });
    return child;
  }
}
