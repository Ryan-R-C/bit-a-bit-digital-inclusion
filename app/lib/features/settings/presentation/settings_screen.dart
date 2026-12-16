import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Settings screen for app configuration.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    required this.onThemeToggle,
    required this.onLogout,
    super.key,
  });

  final VoidCallback onThemeToggle;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajustes'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Theme toggle
            ListTile(
              leading: const Icon(Icons.color_lens),
              title: const Text('Tema'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    themeBrightness == Brightness.light ? 'Claro' : 'Escuro',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right),
                ],
              ),
              onTap: onThemeToggle,
            ),
            const Divider(),

            // About section
            const SizedBox(height: 24),
            Text(
              'Sobre',
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.info),
              title: const Text('Versão'),
              trailing: const Text('1.0.0', style: TextStyle(color: Colors.grey)),
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Termos de uso'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Show terms
              },
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip),
              title: const Text('Privacidade'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                // TODO: Show privacy policy
              },
            ),

            const SizedBox(height: 24),
            // Danger zone
            Text(
              'Zona de risco',
              style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.error),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Sair', style: TextStyle(color: Colors.red)),
              onTap: onLogout,
            ),
          ],
        ),
      ),
      bottomNavigationBar: const AppNavigationBar(
        currentIndex: 2,
        onDestinationSelected: index {},
      ),
    );
  }
}