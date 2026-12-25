import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'class_dates.dart';
import 'problem_message.dart';

/// The students of one class, by its id.
final _studentsProvider = FutureProvider.autoDispose
    .family<List<StudentSummary>, String>(
      (ref, classId) => ref.watch(teacherGatewayProvider)!.students(classId),
      // The screen says it failed and offers to try again.
      retry: (retryCount, error) => null,
    );

/// One of the teacher's classes and its students' progress. Only the teacher
/// sees it, and it is not meant to be projected (RN-39).
class ClassScreen extends ConsumerStatefulWidget {
  const ClassScreen(this.teacherClass, {super.key});

  final TeacherClass teacherClass;

  @override
  ConsumerState<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends ConsumerState<ClassScreen> {
  final _noticeKey = GlobalKey();

  /// How the last action on a student went: done, or why not.
  String? _done;
  String? _problem;
  bool _busy = false;

  Future<void> _openOptions(StudentSummary student) async {
    final chosen = await showDialog<_Option>(
      context: context,
      barrierLabel: 'Fechar',
      builder: (context) => _OptionsDialog(student),
    );
    if (!mounted) return;
    switch (chosen) {
      case _Option.changeDevice:
        await _allowDeviceChange(student);
      case _Option.remove:
        await _remove(student);
      case null:
        break;
    }
  }

  Future<void> _allowDeviceChange(StudentSummary student) => _run(() async {
    final closesAt = await ref
        .read(teacherGatewayProvider)!
        .allowDeviceChange(student.id);
    return 'Troca liberada. Até ${formatTime(closesAt)}, ${student.nickname} '
        'pode entrar no novo aparelho com o mesmo apelido.';
  });

  Future<void> _remove(StudentSummary student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierLabel: 'Fechar',
      builder: (context) => _RemoveDialog(student),
    );
    if (!(confirmed ?? false) || !mounted) return;
    await _run(() async {
      await ref.read(teacherGatewayProvider)!.removeStudent(student.id);
      if (mounted) {
        ref.invalidate(_studentsProvider(widget.teacherClass.id));
      }
      return '${student.nickname} não está mais na turma.';
    });
  }

  /// Runs an action on a student and shows how it went.
  Future<void> _run(Future<String> Function() action) async {
    setState(() {
      _busy = true;
      _done = null;
      _problem = null;
    });
    String? done;
    String? problem;
    try {
      done = await action();
    } on Exception catch (error) {
      debugPrint('Could not change the student: $error');
      problem = connectionProblem;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _done = done;
      _problem = problem;
    });
    // The message is above the list, which may be scrolled past it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final notice = _noticeKey.currentContext;
      if (notice != null) Scrollable.ensureVisible(notice, alignment: 0.5);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teacherClass = widget.teacherClass;
    final code = teacherClass.code;
    final students = ref.watch(_studentsProvider(teacherClass.id));
    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SpaceTokens.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      teacherClass.name,
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.xs),
                  // Spelled out, so "ABC" is not read as a word.
                  Semantics(
                    container: true,
                    label:
                        'Código da turma: ${code.value.split('').join(', ')}',
                    excludeSemantics: true,
                    child: Text(
                      'Código: ${code.display}',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    'Termina em ${formatDay(teacherClass.endsOn)}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: SpaceTokens.md),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.visibility_off_outlined,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: SpaceTokens.xs),
                      Expanded(
                        child: Text(
                          'Esta tela é só sua. Não projete para a turma.',
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  Semantics(
                    header: true,
                    child: Text('Alunos', style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(height: SpaceTokens.sm),
                  if (_done != null || _problem != null)
                    Padding(
                      key: _noticeKey,
                      padding: const EdgeInsets.only(bottom: SpaceTokens.md),
                      child: _problem != null
                          ? ProblemMessage(_problem!)
                          : _DoneMessage(_done!),
                    ),
                  ...switch (students) {
                    AsyncValue(isLoading: true, hasValue: false) ||
                    AsyncValue(isLoading: true, hasError: true) => [
                      Center(
                        child: Semantics(
                          label: 'Carregando',
                          child: const CircularProgressIndicator(),
                        ),
                      ),
                    ],
                    AsyncError() => [
                      const ProblemMessage(connectionProblem),
                      const SizedBox(height: SpaceTokens.md),
                      AppButton(
                        label: 'Tentar de novo',
                        onPressed: () =>
                            ref.invalidate(_studentsProvider(teacherClass.id)),
                      ),
                    ],
                    AsyncValue(value: final list?) when list.isNotEmpty => [
                      for (final student in list)
                        _StudentCard(
                          student,
                          key: ValueKey(student.id),
                          onOptions: _busy ? null : () => _openOptions(student),
                        ),
                    ],
                    _ => [
                      Text(
                        'Nenhum aluno entrou ainda. Dite ou escreva no quadro '
                        'o código da turma.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  },
                  const SizedBox(height: SpaceTokens.lg),
                  AppButton(
                    label: 'Voltar para suas turmas',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An action went well: an icon and words, announced by screen readers.
class _DoneMessage extends StatelessWidget {
  const _DoneMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      container: true,
      liveRegion: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_outline, color: theme.colorScheme.primary),
          const SizedBox(width: SpaceTokens.xs),
          Expanded(child: Text(message, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  const _StudentCard(this.student, {required this.onOptions, super.key});

  final StudentSummary student;
  final VoidCallback? onOptions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: SpaceTokens.sm),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          SpaceTokens.md,
          SpaceTokens.sm,
          SpaceTokens.xs,
          SpaceTokens.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(student.nickname, style: theme.textTheme.titleMedium),
                    Text(switch (student.completedLessons) {
                      0 => 'Nenhuma lição concluída',
                      1 => '1 lição concluída',
                      final count => '$count lições concluídas',
                    }, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
            AppFocusable(
              radius: RadiusTokens.full,
              builder: (context, node) => IconButton(
                focusNode: node,
                tooltip: 'Opções de ${student.nickname}',
                icon: const Icon(Icons.more_vert),
                onPressed: onOptions,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Option { changeDevice, remove }

/// What a teacher can do about one student.
class _OptionsDialog extends StatelessWidget {
  const _OptionsDialog(this.student);

  final StudentSummary student;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      scrollable: true,
      // Narrow margins leave room for large text on small phones.
      insetPadding: const EdgeInsets.all(SpaceTokens.md),
      semanticLabel: 'Opções de ${student.nickname}',
      title: Text(student.nickname),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Trocou de celular ou computador? Libere a troca: são 15 minutos '
            'para entrar no novo aparelho com o mesmo apelido.',
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: SpaceTokens.md),
          AppButton(
            label: 'Liberar troca de aparelho',
            onPressed: () => Navigator.of(context).pop(_Option.changeDevice),
          ),
          const SizedBox(height: SpaceTokens.sm),
          AppButton(
            label: 'Remover da turma',
            variant: AppButtonVariant.outlined,
            onPressed: () => Navigator.of(context).pop(_Option.remove),
          ),
          const SizedBox(height: SpaceTokens.sm),
          AppButton(
            label: 'Fechar',
            variant: AppButtonVariant.text,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

/// Removing deletes the student's progress (RN-42), so it is confirmed.
class _RemoveDialog extends StatelessWidget {
  const _RemoveDialog(this.student);

  final StudentSummary student;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = 'Remover ${student.nickname} da turma?';
    return AlertDialog(
      scrollable: true,
      // Narrow margins leave room for large text on small phones.
      insetPadding: const EdgeInsets.all(SpaceTokens.md),
      semanticLabel: title,
      title: Text(title),
      content: Text(
        'O progresso de ${student.nickname} nesta turma será apagado. Isso '
        'não pode ser desfeito.',
        style: theme.textTheme.bodyLarge,
      ),
      actions: [
        AppButton(
          label: 'Cancelar',
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Remover',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
  }
}
