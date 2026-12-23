import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../lessons/data/data_providers.dart';
import '../../lessons/presentation/lesson_screen.dart';
import '../../lessons/presentation/progress_notifier.dart';
import 'attempt_gain.dart';
import 'challenge_screen.dart';

/// The end of a lesson attempt: the real score, whether it reached the
/// passing percentage of the rules (RN-22), points and new medals. The tone
/// is encouraging: a miss takes nothing away and the lesson can be redone
/// any time (RN-23). When the attempt opened the next lesson of the module
/// (RN-27), "Próxima lição" goes straight to it.
class LessonEndScreen extends ConsumerWidget {
  const LessonEndScreen({
    required this.moduleId,
    required this.result,
    super.key,
  });

  final String moduleId;
  final AttemptResult result;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final rules = ref.watch(gameRulesProvider).value;
    final module = ref.watch(_endContentProvider(moduleId)).value;
    final lessonTitle = module?.lesson(result.lessonId)?.title;
    final gain = ref.watch(attemptGainProvider);
    final thisGain =
        gain != null &&
            gain.moduleId == moduleId &&
            gain.lessonId == result.lessonId
        ? gain
        : null;
    final score = result.score;
    final passed = rules != null && score.passes(rules);
    final percent = (score.correctCount * 100 / score.questionCount).round();
    final lessonOrder = ref.watch(_endLessonOrderProvider(moduleId)).value;
    final progress = ref.watch(progressProvider).value;
    final next = passed && lessonOrder != null && progress != null
        ? _unlockedNext(lessonOrder, progress)
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(lessonTitle ?? 'Fim da lição')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(SpaceTokens.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            passed ? Icons.check_circle : Icons.replay,
                            size: SizeTokens.iconLarge,
                            color: passed
                                ? AppColors.of(context).success
                                : theme.colorScheme.primary,
                          ),
                          const SizedBox(width: SpaceTokens.sm),
                          Expanded(
                            child: Text(
                              passed
                                  ? 'Lição concluída!'
                                  : 'Quase lá! Tente de novo.',
                              style: theme.textTheme.headlineSmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: SpaceTokens.md),
                    Text(
                      'Você acertou ${score.correctCount} de '
                      '${score.questionCount}',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                    AppProgressBar(value: percent / 100, label: 'Acertos'),
                    if (rules != null) ...[
                      const SizedBox(height: SpaceTokens.xs),
                      Text(
                        passed
                            ? 'Você passou do mínimo de '
                                  '${rules.passingPercent}% de acertos.'
                            : 'Para concluir a lição, o mínimo é '
                                  '${rules.passingPercent}% de acertos. '
                                  'Errar não tira pontos. Você pode refazer '
                                  'quando quiser.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                    if (thisGain != null) ...[
                      const SizedBox(height: SpaceTokens.md),
                      Text(
                        thisGain.pointsGained > 0
                            ? 'Pontos ganhos: +${thisGain.pointsGained}'
                            : 'Pontos ganhos: 0',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        'Nível ${thisGain.level} · '
                        '${thisGain.pointsTotal} pontos',
                        style: theme.textTheme.bodyMedium,
                      ),
                      for (final medal in thisGain.newMedals) ...[
                        const SizedBox(height: SpaceTokens.sm),
                        Semantics(
                          liveRegion: true,
                          child: _medalFor(medal, module),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(SpaceTokens.md),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (next != null) ...[
                    AppButton(
                      label: 'Próxima lição',
                      onPressed: () => _openNext(context, next.id),
                    ),
                    const SizedBox(height: SpaceTokens.xs),
                  ],
                  AppButton(
                    label: 'Refazer a lição',
                    variant: next == null
                        ? AppButtonVariant.filled
                        : AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute<void>(
                        builder: (_) => ChallengeScreen(
                          moduleId: moduleId,
                          lessonId: result.lessonId,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.xs),
                  AppButton(
                    label: 'Voltar ao módulo',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => _backToModule(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The lesson after this one, when the lock rule of the domain opens it
  /// (RN-27), the same rule as the module screen; null on the last lesson
  /// of the module.
  Lesson? _unlockedNext(Module module, StudentProgress progress) {
    final index = module.indexOfLesson(result.lessonId);
    if (index < 0 || index + 1 >= module.lessons.length) return null;
    final next = module.lessons[index + 1];
    return isLessonOpen(module, next.id, progress) ? next : null;
  }

  /// Opens [lessonId] in place of the lesson screen under this one, so the
  /// stack stays Module → Lesson.
  void _openNext(BuildContext context, String lessonId) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
    navigator.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => LessonScreen(moduleId: moduleId, lessonId: lessonId),
      ),
    );
  }

  /// Leaves the end screen and the lesson screen under it.
  void _backToModule(BuildContext context) {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
    if (navigator.canPop()) navigator.pop();
  }

  Widget _medalFor(Medal medal, ModuleContent? module) => switch (medal) {
    ModuleCompletedMedal(:final moduleId) => AppMedal(
      kind: MedalKind.moduleCompleted,
      state: MedalState.earned,
      description: moduleId == this.moduleId ? module?.title : null,
    ),
    PerfectLessonMedal() => const AppMedal(
      kind: MedalKind.lessonPerfect,
      state: MedalState.earned,
    ),
    FullNarrationMedal() => const AppMedal(
      kind: MedalKind.narration,
      state: MedalState.earned,
    ),
  };
}

/// The rules of the module, for the order of its lessons (RN-27).
final _endLessonOrderProvider = FutureProvider.autoDispose
    .family<Module?, String>((ref, moduleId) async {
      final repository = await ref.watch(moduleRepositoryProvider.future);
      return repository.module(moduleId);
    });

final _endContentProvider = FutureProvider.autoDispose
    .family<ModuleContent?, String>((ref, moduleId) async {
      final repository = await ref.watch(
        moduleContentRepositoryProvider.future,
      );
      return repository.content(moduleId);
    });
