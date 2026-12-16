import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The 3 provisional navigation destinations for the app's bottom bar.
///
/// Início (home), Medalhas (awards), Ajustes (settings) — fixed order.
/// The destination index maps to [currentIndex] in [AppNavigationBar].
class AppNavigationBar extends StatelessWidget {
  /// Creates an [AppNavigationBar].
  const AppNavigationBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    super.key,
  });

  /// Index of the currently selected destination.
  final int currentIndex;

  /// Called with the destination index when the user taps one.
  final ValueChanged<int> onDestinationSelected;

  static const List<_NavDest> _destinations = [
    _NavDest(Icons.home, Icons.home_outlined, 'Início'),
    _NavDest(Icons.emoji_events, Icons.emoji_events_outlined, 'Medalhas'),
    _NavDest(Icons.settings, Icons.settings_outlined, 'Ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Semantics(
      label: 'Barra de navegação principal',
      child: NavigationBar(
        backgroundColor: cs.surfaceContainer,
        indicatorColor: cs.primaryContainer,
        elevation: Theme.of(context).brightness == Brightness.light ? 2 : 0,
        selectedIndex: currentIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: _destinations.asMap().entries.map((e) {
          final index = e.key;
          final dest = e.value;

          return Semantics(
            button: true,
            label: dest.label,
            child: NavigationDestination(
              icon: Icon(index == currentIndex ? dest.selectedIcon : dest.icon),
              label: dest.label,
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _NavDest {
  const _NavDest(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}