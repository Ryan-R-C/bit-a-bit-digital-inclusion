import 'package:app/features/lessons/presentation/home_page.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Provisional name: decision 12 is open (CLAUDE.md).
const appTitle = 'Inclusão Digital (provisório)';

/// Route of the design system catalog, only in debug builds.
const designCatalogRoute = '/catalogo';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const HomePage(title: appTitle),
      routes: {
        if (kDebugMode)
          designCatalogRoute: (context) => const DesignCatalogPage(),
      },
    );
  }
}
