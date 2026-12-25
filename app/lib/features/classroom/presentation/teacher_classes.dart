import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'teacher_session.dart';

/// The signed-in teacher's classes. A stored account that turns out not to be
/// a teacher's is signed out.
final teacherClassesProvider = FutureProvider.autoDispose<List<TeacherClass>>(
  (ref) async {
    final gateway = ref.watch(teacherGatewayProvider)!;
    if (!await gateway.isTeacher()) {
      await ref.read(teacherSessionProvider.notifier).signOut();
      return const [];
    }
    return gateway.classes();
  },
  // The screen says it failed and offers to try again.
  retry: (retryCount, error) => null,
);

/// The days left of the classes about to be deleted, by class id (RN-41).
final expiryWarningsProvider = FutureProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(teacherGatewayProvider)!.expiryWarnings(),
  // Extra information: the screens work without it.
  retry: (retryCount, error) => null,
);

/// The app's warning that a class is about to be deleted (RN-41): an icon and
/// words.
class ExpiryWarning extends StatelessWidget {
  const ExpiryWarning(this.daysLeft, {super.key});

  final int daysLeft;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.warning_amber_outlined, color: theme.colorScheme.error),
        const SizedBox(width: SpaceTokens.xs),
        Expanded(
          child: Text(switch (daysLeft) {
            <= 0 => 'Será apagada hoje',
            1 => 'Será apagada amanhã',
            _ => 'Será apagada em $daysLeft dias',
          }, style: theme.textTheme.bodyLarge),
        ),
      ],
    );
  }
}
