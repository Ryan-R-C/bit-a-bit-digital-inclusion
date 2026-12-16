import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Screen that displays student progress: points, level, and module completion.
///
/// Shows:
/// - Current points and level
/// - Progress toward next level
/// - Module completion status
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  // Sample data for development - in production this comes from domain layer
  static const _totalPoints = 120;
  static const _currentLevel = 2;
  static const _pointsToNextLevel = 50;
  static const _totalPointsToNextLevel = 170;

  static const _modules = [
    {'id': 'historia-da-computacao', 'title': 'História da Computação', 'completed': true, 'lessons': 3, 'completedLessons': 3},
    {'id': 'pensamento-computacional', 'title': 'Pensamento Computacional', 'completed': true, 'lessons': 3, 'completedLessons': 3},
    {'id': 'seguranca-e-golpes', 'title': 'Segurança e Golpes', 'completed': true, 'lessons': 3, 'completedLessons': 2},
  ];

  @override
  Widget build(BuildContext context) {
    final progress = _totalPointsToNextLevel > 0
        ? _totalPoints / _totalPointsToNextLevel
        : 1.0;

    return Semantics(
      label: 'Tela de progresso - Meu progresso de aprendizagem',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Meu Progresso'),
          leading: Semantics(
            button: true,
            label: 'Voltar',
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack,
            ),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Points and level display
                Semantics(
                  label:
                      'Nível atual: $_currentLevel. Total de pontos: $_totalPoints. Falta ${_totalPointsToNextLevel - _totalPoints} pontos para o próximo nível.',
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.star, size: 24, color: Theme.of(context).colorScheme.secondary),
                              const SizedBox(width: 8),
                              Text(
                                'Nível $_currentLevel',
                                style: Theme.of(context).textTheme.headlineSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Semantics(
                            label: 'Total de pontos: $_totalPoints',
                            child: Text(
                              '$_totalPoints pontos',
                              style: Theme.of(context).textTheme.displayMedium,
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Progress bar to next level
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Próximo nível: ${_totalPointsToNextLevel - _totalPoints} pontos',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 8),
                              Semantics(
                                label: 'Barra de progresso: ${(progress * 100).round()}% do caminho para o próximo nível',
                                child: LinearProgressIndicator(
                                  value: progress,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Module progress
                Semantics(
                  header: true,
                  label: 'Progresso dos módulos',
                  child: Text(
                    'Progresso dos módulos',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: 16),

                Expanded(
                  child: Semantics(
                    label: 'Lista de módulos com suas lições concluídas',
                    child: ListView.separated(
                      itemCount: _modules.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final module = _modules[index];
                        final isCompleted = module['completed'] as bool;
                        final completedLessons = module['completedLessons'] as int;
                        final totalLessons = module['lessons'] as int;
                        final lessonProgress = completedLessons / totalLessons;

                        return Semantics(
                          button: true,
                          label: module['title'] as String,
                          child: AppProgressCard(
                            title: module['title'] as String,
                            isCompleted: isCompleted,
                            progress: lessonProgress,
                            subtitle: '$completedLessons/$totalLessons lições concluídas',
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: const AppNavigationBar(
          currentIndex: 1,
          onDestinationSelected: null,
        ),
      ),
    );
  }
}

/// Card that shows module progress with completion indicator.
class AppProgressCard extends StatelessWidget {
  const AppProgressCard({
    required this.title,
    required this.isCompleted,
    required this.progress,
    required this.subtitle,
    super.key,
  });

  final String title;
  final bool isCompleted;
  final double progress;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      label: isCompleted
          ? '$title concluído. $subtitle.'
          : '$title em progresso. $subtitle.',
      child: Card(
        child: ListTile(
          leading: Icon(
            isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
            color: isCompleted ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
            size: 28,
          ),
          title: Text(
            title,
            style: theme.textTheme.titleMedium,
          ),
          subtitle: Semantics(
            textSelect: true,
            child: Text(subtitle, style: theme.textTheme.bodySmall),
          ),
          trailing: SizedBox(
            width: 80,
            child: Semantics(
              label:
                  'Barra de progresso: ${(progress * 100).round()}% concluído',
              child: LinearProgressIndicator(
                value: isCompleted ? 1.0 : progress,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}