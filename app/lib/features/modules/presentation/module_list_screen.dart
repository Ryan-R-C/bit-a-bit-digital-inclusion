import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A simple module list for development purposes.
/// In production this will receive a list of [Module] from the domain layer
/// along with download status and progress.
class ModuleListScreen extends StatelessWidget {
  const ModuleListScreen({required this.onModuleSelected, super.key});

  final void Function(String moduleId) onModuleSelected;

  // Sample modules for development
  static const _modules = [
    {'id': 'historia-da-computacao', 'title': 'História da Computação'},
    {'id': 'pensamento-computacional', 'title': 'Pensamento Computacional'},
    {'id': 'seguranca-e-golpes', 'title': 'Segurança e Golpes'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Módulos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Search functionality
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // TODO: Refresh modules
            },
          ),
        ],
      ),
      body: const ModuleCatalogView(),
      bottomNavigationBar: const AppNavigationBar(
        currentIndex: 0,
        onDestinationSelected: index {},
      ),
    );
  }
}

/// Development placeholder that shows sample modules.
class ModuleCatalogView extends StatelessWidget {
  const ModuleCatalogView({super.key});

  @override
  Widget build(BuildContext context) {
    // In production this will be a ListView.builder with async data
    const modules = ModuleListScreen._modules;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: modules.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final module = modules[index];
        return AppModuleCard(
          title: module['title'] as String,
          subtitle: null, // Will be added from module data
          state: ModuleCardState.notDownloaded, // Temp state
          onTap: () {
            // TODO: Navigate to module detail
          },
        );
      },
    );
  }
}