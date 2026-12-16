import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:material_ui/material_ui.dart';

/// Screen that displays earned medals and badges.
///
/// Shows unlocked medals in a grid, with descriptions for each.
class MedalsScreen extends StatelessWidget {
  const MedalsScreen({
    required this.onTapMedal,
    super.key,
  });

  final void Function(String medalId) onTapMedal;

  // Sample medals - in production these come from the domain layer
  static const _medals = [
    {
      'id': 'first-lesson',
      'kind': MedalKind.moduleCompleted,
      'name': 'Primeira Lição',
      'description': 'Concluiu a primeira lição de qualquer módulo',
      'earned': true,
    },
    {
      'id': 'perfect-score',
      'kind': MedalKind.lessonPerfect,
      'name': 'Perfeito!',
      'description': 'Acertou 100% de um quiz',
      'earned': true,
    },
    {
      'id': 'module-complete',
      'kind': MedalKind.moduleCompleted,
      'name': 'Completo',
      'description': 'Terminou 5 módulos',
      'earned': false,
    },
    {
      'id': 'ten-quizzes',
      'kind': MedalKind.lessonPerfect,
      'name': 'Quiz Mestre',
      'description': 'Completeu 10 quizzes',
      'earned': false,
    },
    {
      'id': 'streak-7',
      'kind': MedalKind.narration,
      'name': 'Incontável',
      'description': '7 dias consecutivos de estudo',
      'earned': false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    final earnedMedals = _medals.where((m) => m['earned'] as bool).toList();
    final totalMedals = _medals.length;

    return Semantics(
      label: 'Tela de Medalhas',
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Medalhas'),
          // Semantics label for screen reader
          semanticsLabel: 'Medalhas - Tela de conquistas do aluno',
        ),
        body: SafeArea(
          child: Column(
            children: [
              // Progress summary
              Padding(
                padding: const EdgeInsets.all(16),
                child: Semantics(
                  label: '${earnedMedals.length} de $totalMedals medalhas conquistadas',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${earnedMedals.length} de $totalMedals conquistadas',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ),

              // Medals grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 1,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _medals.length,
                  itemBuilder: (context, index) {
                    final medal = _medals[index];
                    final earned = medal['earned'] as bool;
                    return Semantics(
                      label: medal['name'] as String,
                      description: medal['description'] as String,
                      button: true,
                      enabled: true,
                      child: GestureDetector(
                        onTap: () => onTapMedal(medal['id'] as String),
                        child: AppMedal(
                          kind: medal['kind'] as MedalKind,
                          state: earned ? MedalState.earned : MedalState.locked,
                          description: medal['description'] as String?,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: const AppNavigationBar(
          currentIndex: 2,
          onDestinationSelected: null,
        ),
      ),
    );
  }
}