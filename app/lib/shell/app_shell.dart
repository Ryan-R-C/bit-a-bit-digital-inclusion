import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/classroom/presentation/enter_class_screen.dart';
import '../features/classroom/presentation/session.dart';
import '../features/classroom/presentation/teacher_home_screen.dart';
import '../features/classroom/presentation/teacher_session.dart';
import '../features/lessons/presentation/medals_screen.dart';
import '../features/lessons/presentation/reading_screen.dart';
import '../features/lessons/presentation/trail_screen.dart';

/// Destinations of the approved sketch (PR #20): Trilha, Medalhas, Leitura.
const shellDestinations = [
  AppDestination(
    label: 'Trilha',
    icon: Icons.route_outlined,
    selectedIcon: Icons.route,
  ),
  AppDestination(
    label: 'Medalhas',
    icon: Icons.emoji_events_outlined,
    selectedIcon: Icons.emoji_events,
  ),
  AppDestination(
    label: 'Leitura',
    icon: Icons.chrome_reader_mode_outlined,
    selectedIcon: Icons.chrome_reader_mode,
  ),
];

/// Entry screen until the student joins a class (RN-02); then the three
/// tabs with the navigation bar (15-13: no bar before joining). A signed-in
/// teacher gets the teacher home instead (RN-36).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider);
    if (session.isLoading && !session.hasValue) {
      return Scaffold(
        body: Center(
          child: Semantics(
            label: 'Carregando',
            child: const CircularProgressIndicator(),
          ),
        ),
      );
    }
    if (session.value == null) {
      // The next student starts on the first tab.
      _index = 0;
      return ref.watch(teacherSessionProvider)
          ? const TeacherHomeScreen()
          : const EnterClassScreen();
    }
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [TrailScreen(), MedalsScreen(), ReadingScreen()],
      ),
      bottomNavigationBar: AppNavigationBar(
        currentIndex: _index,
        destinations: shellDestinations,
        onDestinationSelected: (index) => setState(() => _index = index),
      ),
    );
  }
}
