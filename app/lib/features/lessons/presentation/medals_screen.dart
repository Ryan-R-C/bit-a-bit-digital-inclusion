import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_providers.dart';
import 'progress_notifier.dart';

/// The downloaded modules and the title of each one, from its content.
final class _Library {
  const _Library(this.modules, this.titles);

  final List<Module> modules;

  /// By module id. A module without content has no title here.
  final Map<String, String> titles;
}

final _libraryProvider = FutureProvider<_Library>((ref) async {
  final modules = await (await ref.watch(moduleRepositoryProvider.future))
      .downloadedModules();
  final contents = await ref.watch(moduleContentRepositoryProvider.future);
  final titles = <String, String>{};
  for (final module in modules) {
    final title = (await contents.content(module.id))?.title;
    if (title != null) titles[module.id] = title;
  }
  return _Library(modules, titles);
});

/// The medals tab (RN-30): every medal of the downloaded modules, earned or
/// still to earn, each with the way to earn it.
class MedalsScreen extends ConsumerWidget {
  const MedalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(_libraryProvider);
    final progress = ref.watch(progressProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Medalhas')),
      body: switch ((library, progress)) {
        (AsyncData(value: final shelf), AsyncData(value: final saved)) =>
          shelf.modules.isEmpty
              ? const _Message(
                  'As medalhas aparecem depois de baixar um módulo.',
                )
              : _MedalList(
                  library: shelf,
                  earned: earnedMedals(saved, shelf.modules),
                ),
        (AsyncError(), _) || (_, AsyncError()) => const _Message(
          'Não foi possível carregar as medalhas.',
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _MedalList extends StatelessWidget {
  const _MedalList({required this.library, required this.earned});

  final _Library library;
  final Set<Medal> earned;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SpaceTokens.md),
      children: [
        for (final medal in availableMedals(library.modules))
          Padding(
            padding: const EdgeInsets.only(bottom: SpaceTokens.sm),
            child: _tile(medal, earned.contains(medal)),
          ),
      ],
    );
  }

  AppMedal _tile(Medal medal, bool isEarned) {
    final state = isEarned ? MedalState.earned : MedalState.locked;
    return switch (medal) {
      ModuleCompletedMedal(:final moduleId) => AppMedal(
        kind: MedalKind.moduleCompleted,
        state: state,
        description: library.titles[moduleId],
      ),
      PerfectLessonMedal() => AppMedal(
        kind: MedalKind.lessonPerfect,
        state: state,
        description:
            'Chegar a 100% de acertos numa lição, em qualquer tentativa',
      ),
      FullNarrationMedal() => AppMedal(
        kind: MedalKind.narration,
        state: state,
        description: 'Ouvir a narração de uma lição até o fim',
      ),
    };
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(SpaceTokens.md),
      children: [Text(text, textAlign: TextAlign.center)],
    );
  }
}
