import 'package:app/features/lessons/presentation/home_page.dart';
import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Provisional name: decision 12 is open (CLAUDE.md).
const appTitle = 'Inclusão Digital (provisório)';

/// Debug-only catalog page gate.
///
/// Enable with: `flutter run --dart-define=DESIGN_CATALOG=true`
///
/// In release mode, the flag is false and the catalog is never shown.
bool _showCatalog = const bool.fromEnvironment('DESIGN_CATALOG');

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: _showCatalog ? const CatalogPage() : const HomePage(title: appTitle),
    );
  }
}