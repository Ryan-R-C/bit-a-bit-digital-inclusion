import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:domain/domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../lessons/data/data_providers.dart';
import '../../lessons/presentation/progress_notifier.dart';
import 'attempt_gain.dart';
import 'challenge_data.dart';
import 'lesson_end_screen.dart';

/// One attempt at the questions of a lesson (RN-14 to RN-21).
///
/// The student picks an answer and only then confirms. Nothing shows the
/// right answer before that, and after confirming the answer cannot change
/// (RN-18). The grading is the domain's; this screen only shows it.
class ChallengeScreen extends ConsumerWidget {
  const ChallengeScreen({
    required this.moduleId,
    required this.lessonId,
    super.key,
  });

  final String moduleId;
  final String lessonId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(challengeDataProvider((moduleId, lessonId)));
    return data.when(
      data: (data) => _ChallengeBody(
        moduleId: moduleId,
        data: data,
        // A new attempt for each opening of the screen.
        key: ValueKey('$moduleId/$lessonId'),
      ),
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(SpaceTokens.md),
            child: Text(
              'Não foi possível abrir os desafios. '
              'Volte e confira se o módulo está baixado.',
            ),
          ),
        ),
      ),
    );
  }
}

class _ChallengeBody extends ConsumerStatefulWidget {
  const _ChallengeBody({required this.moduleId, required this.data, super.key});

  final String moduleId;
  final ChallengeData data;

  @override
  ConsumerState<_ChallengeBody> createState() => _ChallengeBodyState();
}

class _ChallengeBodyState extends ConsumerState<_ChallengeBody> {
  late Attempt _attempt = Attempt.start(widget.data.lesson);

  /// The attempt after the confirmed answer, and its grade. Both are null
  /// until the student confirms.
  Attempt? _next;
  Grade? _grade;

  /// The answer being built.
  String? _chosenOptionId;
  final List<int> _chosenWordIndexes = [];

  bool _finishing = false;
  bool _failed = false;
  final _feedbackKey = GlobalKey();

  Question get _question => _attempt.currentQuestion!;

  bool get _confirmed => _grade != null;

  bool get _hasAnswer => switch (_question) {
    SingleChoiceQuestion() => _chosenOptionId != null,
    BuildAnswerQuestion() => _chosenWordIndexes.isNotEmpty,
  };

  void _confirm() {
    if (_confirmed || !_hasAnswer) return;
    final question = _question;
    final answer = switch (question) {
      SingleChoiceQuestion() => ChoiceAnswer(_chosenOptionId!),
      BuildAnswerQuestion(:final words) => WordsAnswer([
        for (final index in _chosenWordIndexes) words[index],
      ]),
    };
    final (next, grade) = _attempt.answer(answer);
    setState(() {
      _next = next;
      _grade = grade;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _feedbackKey.currentContext;
      if (context != null && context.mounted) {
        Scrollable.ensureVisible(context, duration: Duration.zero);
      }
    });
  }

  Future<void> _advance() async {
    final next = _next!;
    if (!next.isFinished) {
      setState(() {
        _attempt = next;
        _next = null;
        _grade = null;
        _chosenOptionId = null;
        _chosenWordIndexes.clear();
      });
      return;
    }
    await _finish(next);
  }

  Future<void> _finish(Attempt finished) async {
    final rules = widget.data.rules;
    if (_finishing) return;
    if (rules == null) {
      setState(() => _failed = true);
      return;
    }
    setState(() {
      _finishing = true;
      _failed = false;
    });
    try {
      final result = finished.result;
      final notifier = ref.read(progressProvider.notifier);
      final before = await ref.read(progressProvider.future);
      final modules = await (await ref.read(moduleRepositoryProvider.future))
          .downloadedModules();
      // Saves on the device and queues it for sync (RN-34).
      await notifier.recordAttempt(widget.moduleId, result, rules);
      final after = await ref.read(progressProvider.future);
      final points = totalPoints(after, rules);
      ref
          .read(attemptGainProvider.notifier)
          .set(
            AttemptGain(
              moduleId: widget.moduleId,
              lessonId: result.lessonId,
              pointsGained: points - totalPoints(before, rules),
              pointsTotal: points,
              level: levelFor(points, rules),
              newMedals: earnedMedals(
                after,
                modules,
              ).difference(earnedMedals(before, modules)),
            ),
          );
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              LessonEndScreen(moduleId: widget.moduleId, result: result),
        ),
      );
    } on Object {
      if (!mounted) return;
      setState(() {
        _finishing = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = widget.data;
    final question = _question;
    final content = data.lessonContent.questions[question.id];
    final total = data.lesson.questions.length;
    final number = _attempt.answeredCount + 1;
    final isLast = number == total;
    final grade = _grade;

    return Scaffold(
      appBar: AppBar(title: Text(data.lessonContent.title)),
      body: SafeArea(
        child: content == null
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(SpaceTokens.md),
                  child: Text('Esta pergunta não está no módulo baixado.'),
                ),
              )
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(SpaceTokens.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AppProgressBar(
                            value: (number - 1) / total,
                            label: 'Pergunta $number de $total',
                          ),
                          const SizedBox(height: SpaceTokens.md),
                          Semantics(
                            header: true,
                            child: Text(
                              content.prompt,
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                          const SizedBox(height: SpaceTokens.md),
                          ..._answerArea(question, content),
                          if (grade != null) ...[
                            const SizedBox(height: SpaceTokens.md),
                            KeyedSubtree(
                              key: _feedbackKey,
                              child: AppFeedbackPanel(
                                kind: grade.isCorrect
                                    ? AppFeedbackPanelKind.correct
                                    : AppFeedbackPanelKind.notYet,
                                message: _feedbackMessage(
                                  question,
                                  content,
                                  grade,
                                ),
                              ),
                            ),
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
                        if (_failed)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: SpaceTokens.xs,
                            ),
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                data.rules == null
                                    ? 'Faltam as regras do jogo neste '
                                          'aparelho. Atualize o conteúdo.'
                                    : 'Não deu para salvar. Toque de novo.',
                              ),
                            ),
                          ),
                        if (!_confirmed)
                          AppButton(
                            label: 'Confirmar',
                            onPressed: _hasAnswer ? _confirm : null,
                          )
                        else
                          AppButton(
                            label: isLast ? 'Ver resultado' : 'Próxima',
                            onPressed: _finishing ? null : _advance,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  /// "Resposta certa" line plus the explanation after a miss (RN-19).
  String _feedbackMessage(
    Question question,
    QuestionContent content,
    Grade grade,
  ) {
    if (grade.isCorrect) return grade.explanation;
    final right = switch (grade.correctAnswer) {
      ChoiceAnswer(:final optionId) => _optionLabel(content, optionId),
      WordsAnswer(:final words) => words.join(' '),
    };
    return 'Resposta certa: $right\n${grade.explanation}';
  }

  String _optionLabel(QuestionContent content, String optionId) {
    final text = content.optionTexts[optionId];
    if (text != null) return text;
    final imageId = content.optionImageIds[optionId];
    final image = imageId == null
        ? null
        : widget.data.moduleContent.images[imageId];
    return image?.alt ?? optionId;
  }

  List<Widget> _answerArea(Question question, QuestionContent content) =>
      switch (question) {
        SingleChoiceQuestion() => _choiceOptions(question, content),
        BuildAnswerQuestion() => _buildAnswer(question),
      };

  AnswerOptionState _optionState(String optionId, bool isCorrect) {
    final grade = _grade;
    if (grade == null) {
      return optionId == _chosenOptionId
          ? AnswerOptionState.selected
          : AnswerOptionState.normal;
    }
    if (optionId == _chosenOptionId) {
      return grade.isCorrect
          ? AnswerOptionState.correct
          : AnswerOptionState.notYet;
    }
    // After a miss the right option is shown too (RN-19).
    return isCorrect && !grade.isCorrect
        ? AnswerOptionState.correct
        : AnswerOptionState.normal;
  }

  List<Widget> _choiceOptions(
    SingleChoiceQuestion question,
    QuestionContent content,
  ) {
    return [
      Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final option in question.options) ...[
              Builder(
                builder: (context) {
                  final state = _optionState(option.id, option.isCorrect);
                  final VoidCallback? onTap = _confirmed
                      ? null
                      : () => setState(() => _chosenOptionId = option.id);
                  final imageId = content.optionImageIds[option.id];
                  if (question.type == QuestionType.singleChoiceImage &&
                      imageId != null) {
                    return _ImageOption(
                      moduleId: widget.moduleId,
                      imageId: imageId,
                      alt: widget.data.moduleContent.images[imageId]?.alt ?? '',
                      state: state,
                      onPressed: onTap,
                    );
                  }
                  return AppAnswerOption(
                    label: content.optionTexts[option.id] ?? option.id,
                    state: state,
                    onPressed: onTap,
                  );
                },
              ),
              const SizedBox(height: SpaceTokens.xs),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _buildAnswer(BuildAnswerQuestion question) {
    final theme = Theme.of(context);
    final words = question.words;
    return [
      Text(
        'Toque nas palavras na ordem certa. Toque de novo para tirar.',
        style: theme.textTheme.bodyMedium,
      ),
      const SizedBox(height: SpaceTokens.sm),
      Semantics(
        container: true,
        label: 'Sua resposta',
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: theme.colorScheme.outline,
              width: BorderWidthTokens.standard,
            ),
            borderRadius: const BorderRadius.all(
              Radius.circular(RadiusTokens.md),
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: SizeTokens.touchTargetComfortable,
              minWidth: double.infinity,
            ),
            child: Padding(
              padding: const EdgeInsets.all(SpaceTokens.xs),
              child: _chosenWordIndexes.isEmpty
                  ? Text(
                      'Sua resposta aparece aqui.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Wrap(
                      spacing: SpaceTokens.xs,
                      runSpacing: SpaceTokens.xs,
                      children: [
                        // Merged, so the hint is read with each word and
                        // not with the "Sua resposta" box.
                        for (final index in _chosenWordIndexes)
                          MergeSemantics(
                            child: Semantics(
                              hint: _confirmed ? null : 'Toque para tirar',
                              child: AppButton(
                                label: words[index],
                                icon: _confirmed ? null : Icons.close,
                                onPressed: _confirmed
                                    ? null
                                    : () => setState(
                                        () => _chosenWordIndexes.remove(index),
                                      ),
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
          ),
        ),
      ),
      const SizedBox(height: SpaceTokens.md),
      Text('Palavras', style: theme.textTheme.labelLarge),
      const SizedBox(height: SpaceTokens.xs),
      Wrap(
        spacing: SpaceTokens.xs,
        runSpacing: SpaceTokens.xs,
        children: [
          for (var index = 0; index < words.length; index++)
            AppButton(
              label: words[index],
              variant: AppButtonVariant.outlined,
              onPressed: _confirmed || _chosenWordIndexes.contains(index)
                  ? null
                  : () => setState(() => _chosenWordIndexes.add(index)),
            ),
        ],
      ),
    ];
  }
}

/// A single choice option shown as an image. The image alternative text is
/// the label for screen readers (RN-14), and the state shows in the border,
/// the icon and a written word, never in color alone.
class _ImageOption extends ConsumerWidget {
  const _ImageOption({
    required this.moduleId,
    required this.imageId,
    required this.alt,
    required this.state,
    required this.onPressed,
  });

  final String moduleId;
  final String imageId;
  final String alt;
  final AnswerOptionState state;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = AppColors.of(context);
    final bytes = ref.watch(challengeImageProvider((moduleId, imageId)));

    final (background, foreground, border, borderWidth) = switch (state) {
      AnswerOptionState.correct => (
        colors.successContainer,
        colors.onSuccessContainer,
        colors.success,
        BorderWidthTokens.selected,
      ),
      AnswerOptionState.notYet => (
        colors.notYetContainer,
        colors.onNotYetContainer,
        colors.notYet,
        BorderWidthTokens.selected,
      ),
      AnswerOptionState.selected => (
        scheme.surface,
        scheme.onSurface,
        scheme.primary,
        BorderWidthTokens.selected,
      ),
      _ => (
        scheme.surface,
        scheme.onSurface,
        scheme.outline,
        BorderWidthTokens.standard,
      ),
    };
    final (icon, word) = switch (state) {
      AnswerOptionState.selected => (Icons.radio_button_checked, null),
      AnswerOptionState.correct => (
        Icons.check_circle,
        AppAnswerOption.correctWord,
      ),
      AnswerOptionState.notYet => (Icons.replay, AppAnswerOption.notYetWord),
      _ => (Icons.radio_button_unchecked, null),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: const BorderRadius.all(Radius.circular(RadiusTokens.md)),
      side: BorderSide(color: border, width: borderWidth),
    );
    final spoken = word == null ? alt : '$alt, $word';

    final enabled = onPressed != null;

    // Like AppAnswerOption: the ink well's tap and focus merge into one node
    // whose label is the alternative text, so keyboards and screen readers
    // reach image options the same way as text options.
    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: state == AnswerOptionState.selected,
        inMutuallyExclusiveGroup: true,
        label: spoken,
        child: Material(
          color: background,
          shape: shape,
          child: InkWell(
            onTap: onPressed,
            canRequestFocus: enabled,
            customBorder: shape,
            child: ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: SizeTokens.touchTargetComfortable,
                  minWidth: double.infinity,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(SpaceTokens.sm),
                  child: Row(
                    children: [
                      Icon(icon, size: SizeTokens.icon, color: foreground),
                      const SizedBox(width: SpaceTokens.sm),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: SizeTokens.touchTarget,
                            maxHeight: 96,
                          ),
                          child: bytes.when(
                            data: (data) => data == null
                                ? _Missing(color: foreground, alt: alt)
                                : Image.memory(
                                    data,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) =>
                                        _Missing(color: foreground, alt: alt),
                                  ),
                            loading: () => const SizedBox.shrink(),
                            error: (_, _) =>
                                _Missing(color: foreground, alt: alt),
                          ),
                        ),
                      ),
                      if (word != null) ...[
                        const SizedBox(width: SpaceTokens.sm),
                        Text(
                          word,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Shown while the image cannot be read: the alternative text keeps the
/// option answerable.
class _Missing extends StatelessWidget {
  const _Missing({required this.color, required this.alt});

  final Color color;
  final String alt;

  @override
  Widget build(BuildContext context) => Center(
    child: Text(
      alt,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
    ),
  );
}
