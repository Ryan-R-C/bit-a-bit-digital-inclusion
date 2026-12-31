import 'package:app/features/classroom/presentation/back_to_entry.dart';
import 'package:app/features/lessons/presentation/progress_sync_triggers.dart';
import 'package:app/shell/app_shell.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Provisional name: decision 12 is open (CLAUDE.md).
const appTitle = 'Inclusão Digital (provisório)';

/// Route of the design system catalog, only in debug builds.
const designCatalogRoute = '/catalogo';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigatorKey = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: _navigatorKey,
      title: appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // Around the navigator, so it stays active under every screen.
      builder: (context, child) => BackToEntry(
        navigatorKey: _navigatorKey,
        child: ProgressSyncTriggers(child: child!),
      ),
      home: const AppShell(),
      routes: {
        if (kDebugMode)
          designCatalogRoute: (context) => const DesignCatalogPage(),
      },
    );
  }
}
