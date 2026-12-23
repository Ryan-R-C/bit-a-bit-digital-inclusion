import 'package:material_ui/material_ui.dart';

import '../app_colors.dart';
import '../generated/tokens.g.dart';

/// A destination of [AppNavigationBar].
final class AppDestination {
  /// Creates an [AppDestination].
  const AppDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  /// Visible label, always shown.
  final String label;

  /// Icon when not selected.
  final IconData icon;

  /// Icon when selected (filled), so selection is not color alone.
  final IconData selectedIcon;
}

/// Bottom navigation with labels always visible and a selection shown by
/// the indicator, a filled icon and the selected semantics.
class AppNavigationBar extends StatelessWidget {
  /// Creates an [AppNavigationBar].
  const AppNavigationBar({
    required this.currentIndex,
    required this.onDestinationSelected,
    this.destinations = provisionalDestinations,
    super.key,
  });

  /// The student's three tabs: trail, medals and reading.
  static const provisionalDestinations = [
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

  /// Index of the selected destination.
  final int currentIndex;

  /// Called with the index of the tapped destination.
  final ValueChanged<int> onDestinationSelected;

  /// The destinations, in order.
  final List<AppDestination> destinations;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final focus = AppColors.of(context).focus;
    return NavigationBarTheme(
      data: NavigationBarThemeData(
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        height: 80,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        overlayColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? focus.withValues(alpha: 0.24)
              : const Color(0x00000000),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => theme.textTheme.labelLarge?.copyWith(
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : scheme.onSurfaceVariant,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: SizeTokens.icon,
            color: states.contains(WidgetState.selected)
                ? scheme.onPrimaryContainer
                : scheme.onSurfaceVariant,
          ),
        ),
      ),
      child: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: onDestinationSelected,
        destinations: [
          for (final destination in destinations)
            NavigationDestination(
              icon: Icon(destination.icon),
              selectedIcon: Icon(destination.selectedIcon),
              label: destination.label,
            ),
        ],
      ),
    );
  }
}
