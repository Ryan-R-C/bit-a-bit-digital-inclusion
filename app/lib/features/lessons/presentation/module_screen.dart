import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/data_providers.dart';
import 'lesson_screen.dart';
import 'progress_notifier.dart';

/// The text and the rules of one downloaded module.
typedef _ModuleView = ({ModuleContent? content, Module? module});

final _moduleViewProvider = FutureProvider.family<_ModuleView, String>((
  ref,
  moduleId,
) async {
  final module = await (await ref.watch(moduleRepositoryProvider.future))
      .module(moduleId);
  final content = await (await ref.watch(
    moduleContentRepositoryProvider.future,
  )).content(moduleId);
  return (content: content, module: module);
});

/// Screen 03: the lessons of a module, in order (RN-27), each with its state
/// in words. A done lesson can be redone (RN-23).
class ModuleScreen extends ConsumerWidget {
  const ModuleScreen({required this.moduleId, super.key});

  final String moduleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(_moduleViewProvider(moduleId));
    final progress = ref.watch(progressProvider);
    final theme = Theme.of(context);

    Widget message(String text) => Center(
      child: Padding(
        padding: const EdgeInsets.all(SpaceTokens.md),
        child: Text(text, textAlign: TextAlign.center),
      ),
    );

    final data = view.value;
    final student = progress.value;
    final Widget body;
    if (view.hasError || progress.hasError) {
      body = message(
        'Não foi possível abrir este módulo. Volte e tente de novo.',
      );
    } else if (data == null || student == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (data.module == null || data.content == null) {
      body = message(
        'Este módulo não está baixado. Volte à Trilha e toque em "Baixar".',
      );
    } else {
      body = _Lessons(
        module: data.module!,
        content: data.content!,
        progress: student,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          data?.content?.title ?? 'Módulo',
          style: theme.textTheme.titleLarge,
        ),
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Lessons extends StatelessWidget {
  const _Lessons({
    required this.module,
    required this.content,
    required this.progress,
  });

  final Module module;
  final ModuleContent content;
  final StudentProgress progress;

  String _lessonTitle(String lessonId) =>
      content.lesson(lessonId)?.title ?? lessonId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completion = moduleCompletion(module, progress);
    final next = nextLesson(module, progress);
    return ListView(
      padding: const EdgeInsets.all(SpaceTokens.md),
      children: [
        Text(content.description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: SpaceTokens.md),
        AppProgressBar(
          value: completion.fraction,
          label:
              '${completion.completed} de ${completion.total} lições '
              'concluídas',
        ),
        const SizedBox(height: SpaceTokens.md),
        for (var i = 0; i < module.lessons.length; i++) ...[
          _lessonCard(context, i, isNext: module.lessons[i].id == next?.id),
          const SizedBox(height: SpaceTokens.sm),
        ],
      ],
    );
  }

  Widget _lessonCard(BuildContext context, int index, {required bool isNext}) {
    final lesson = module.lessons[index];
    final state = progress.lesson(module.id, lesson.id);
    final open = isLessonOpen(module, lesson.id, progress);
    final title = _lessonTitle(lesson.id);
    final best = state.best;

    final (LessonCardState cardState, String subtitle) = state.completed
        ? (
            LessonCardState.done,
            [
              if (best != null)
                'Melhor resultado: ${best.correctCount} de '
                    '${best.questionCount} acertos',
              'Toque para refazer',
            ].join(' · '),
          )
        : open
        ? (
            LessonCardState.available,
            isNext ? 'Próxima lição · toque para começar' : 'Toque para fazer',
          )
        : (
            LessonCardState.blocked,
            'Conclua "${_lessonTitle(module.lessons[index - 1].id)}" para abrir',
          );

    final card = AppLessonCard(
      title: title,
      subtitle: subtitle,
      state: cardState,
      onTap: open
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    LessonScreen(moduleId: module.id, lessonId: lesson.id),
              ),
            )
          : null,
    );
    if (!isNext) return card;
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(RadiusTokens.lg + 4)),
        border: Border.all(color: scheme.primary, width: 3),
      ),
      child: Padding(padding: const EdgeInsets.all(4), child: card),
    );
  }
}
