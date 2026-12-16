import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// A simple module list for development purposes.
/// In production this will receive a list of [Module] from the domain layer
/// along with download status and progress.
class ModuleListScreen extends StatelessWidget {
  const ModuleListScreen({
    required this.onModuleSelected,
    this.onProgress,
    super.key,
  });

  final void Function(String moduleId) onModuleSelected;
  final VoidCallback? onProgress;

  // Sample modules for development
  static const _modules = [
    {'id': 'historia-da-computacao', 'title': 'História da Computação'},
    {'id': 'pensamento-computacional', 'title': 'Pensamento Computacional'},
    {'id': 'seguranca-e-golpes', 'title': 'Segurança e Golpes'},
  ];

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tela de módulos',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Módulos'),
          actions: [
            Semantics(
              button: true,
              label: 'Pesquisar módulos',
              child: IconButton(
                icon: const Icon(Icons.search),
                onPressed: () {
                  // TODO: Search functionality
                },
              ),
            ),
            Semantics(
              button: true,
              label: 'Ver progresso',
              child: IconButton(
                icon: const Icon(Icons.show_chart),
                onPressed: onProgress ?? () {},
              ),
            ),
          ],
        ),
        body: const ModuleCatalogView(),
        bottomNavigationBar: const AppNavigationBar(
          currentIndex: 0,
          onDestinationSelected: null,
        ),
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

    return Semantics(
      label: 'Lista de módulos disponíveis',
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: modules.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final module = modules[index];
          return Semantics(
            button: true,
            label: module['title'] as String,
            child: AppModuleCard(
              title: module['title'] as String,
              state: ModuleCardState.notDownloaded, // Temp state
            ),
          );
        },
      ),
    );
  }
}