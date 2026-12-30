import 'package:data/data.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'catalog_modules.dart';
import 'class_dates.dart';
import 'class_modules_screen.dart';
import 'problem_message.dart';
import 'teacher_classes.dart';

/// The students of one class, by its id.
final _studentsProvider = FutureProvider.autoDispose
    .family<List<StudentSummary>, String>(
      (ref, classId) => ref.watch(teacherGatewayProvider)!.students(classId),
      // The screen says it failed and offers to try again.
      retry: (retryCount, error) => null,
    );

/// The part of the class screen an action belongs to.
enum _Area { modules, students, deletion }

/// How the last action went, shown in its part of the screen.
typedef _Notice = ({_Area area, String message, bool failed});

/// One of the teacher's classes: its modules, its students' progress and its
/// deletion. Only the teacher sees it, and it is not meant to be projected
/// (RN-39). Pops with the class name if the class was deleted.
class ClassScreen extends ConsumerStatefulWidget {
  const ClassScreen(this.teacherClass, {super.key});

  final TeacherClass teacherClass;

  @override
  ConsumerState<ClassScreen> createState() => _ClassScreenState();
}

class _ClassScreenState extends ConsumerState<ClassScreen> {
  final _noticeKey = GlobalKey();

  /// The class as it is now: its modules may be changed here.
  late TeacherClass _class = widget.teacherClass;

  _Notice? _notice;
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

  Future<void> _allowDeviceChange(StudentSummary student) =>
      _run(_Area.students, () async {
        final closesAt = await ref
            .read(teacherGatewayProvider)!
            .allowDeviceChange(student.id);
        return 'Troca liberada. Até ${formatTime(closesAt)}, '
            '${student.nickname} pode entrar no novo aparelho com o mesmo '
            'apelido.';
      });

  Future<void> _remove(StudentSummary student) async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierLabel: 'Fechar',
      builder: (context) => _RemoveDialog(student),
    );
    if (!(confirmed ?? false) || !mounted) return;
    await _run(_Area.students, () async {
      await ref.read(teacherGatewayProvider)!.removeStudent(student.id);
      if (mounted) ref.invalidate(_studentsProvider(_class.id));
      return '${student.nickname} não está mais na turma.';
    });
  }

  Future<void> _changeModules() async {
    setState(() => _notice = null);
    final updated = await Navigator.of(context).push<TeacherClass>(
      MaterialPageRoute<TeacherClass>(
        builder: (context) => ClassModulesScreen(_class),
      ),
    );
    if (updated == null || !mounted) return;
    // The home shows this class from its list.
    ref.invalidate(teacherClassesProvider);
    setState(() => _class = updated);
    _show((area: _Area.modules, message: 'Módulos salvos.', failed: false));
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierLabel: 'Fechar',
      builder: (context) => _DeleteDialog(_class),
    );
    if (!(confirmed ?? false) || !mounted) return;
    await _run(_Area.deletion, () async {
      await ref.read(teacherGatewayProvider)!.deleteClass(_class.id);
      if (mounted) {
        ref.invalidate(teacherClassesProvider);
        Navigator.of(context).pop(_class.name);
      }
      return null;
    });
  }

  /// Runs an action and shows how it went, unless it has nothing to say.
  Future<void> _run(_Area area, Future<String?> Function() action) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    _Notice? notice;
    try {
      final done = await action();
      if (done != null) notice = (area: area, message: done, failed: false);
    } on Exception catch (error) {
      debugPrint('Could not change the class: $error');
      notice = (area: area, message: connectionProblem, failed: true);
    }
    // A deleted class is leaving the screen.
    if (!mounted || (area == _Area.deletion && notice == null)) return;
    setState(() => _busy = false);
    if (notice != null) _show(notice);
  }

  void _show(_Notice notice) {
    setState(() => _notice = notice);
    // The screen may be scrolled away from the message.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _noticeKey.currentContext;
      if (context != null) Scrollable.ensureVisible(context, alignment: 0.5);
    });
  }

  List<Widget> _noticeIn(_Area area) => [
    if (_notice case (area: final at, :final message, :final failed)
        when at == area)
      Padding(
        key: _noticeKey,
        padding: const EdgeInsets.only(bottom: SpaceTokens.md),
        child: failed ? ProblemMessage(message) : DoneMessage(message),
      ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final teacherClass = _class;
    final code = teacherClass.code;
    final students = ref.watch(_studentsProvider(teacherClass.id));
    final catalog = ref.watch(catalogModulesProvider);
    final titles = {
      for (final module in catalog.value ?? const <CatalogEntry>[])
        module.id: module.title,
    };
    final daysLeft = ref.watch(expiryWarningsProvider).value?[teacherClass.id];
    final scaffold = Scaffold(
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
                  if (daysLeft != null) ...[
                    const SizedBox(height: SpaceTokens.xs),
                    ExpiryWarning(daysLeft),
                  ],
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
                    child: Text(
                      'Módulos da turma',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.sm),
                  ..._noticeIn(_Area.modules),
                  if (teacherClass.moduleIds.isEmpty)
                    Text(
                      'Nenhum módulo escolhido ainda.',
                      style: theme.textTheme.bodyLarge,
                    )
                  else if (!catalog.isLoading)
                    for (final id in teacherClass.moduleIds)
                      Padding(
                        padding: const EdgeInsets.only(bottom: SpaceTokens.xs),
                        child: Text(
                          titles[id] ?? id,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                  const SizedBox(height: SpaceTokens.sm),
                  AppButton(
                    label: 'Mudar módulos',
                    variant: AppButtonVariant.outlined,
                    onPressed: _busy ? null : _changeModules,
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  Semantics(
                    header: true,
                    child: Text('Alunos', style: theme.textTheme.titleLarge),
                  ),
                  const SizedBox(height: SpaceTokens.sm),
                  ..._noticeIn(_Area.students),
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
                    onPressed: _busy
                        ? null
                        : () => Navigator.of(context).maybePop(),
                  ),
                  // Apart from everything else: it cannot be undone.
                  const SizedBox(height: SpaceTokens.lg),
                  const Divider(),
                  const SizedBox(height: SpaceTokens.lg),
                  ..._noticeIn(_Area.deletion),
                  AppButton(
                    label: 'Apagar turma',
                    icon: Icons.delete_outline,
                    variant: AppButtonVariant.outlined,
                    onPressed: _busy ? null : _delete,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    // Leaving in the middle of an action would hide how it went.
    return PopScope(canPop: !_busy, child: scaffold);
  }
}

/// Deleting a class deletes what its students left in it (RN-42), so it is
/// confirmed.
class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog(this.teacherClass);

  final TeacherClass teacherClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = 'Apagar a turma ${teacherClass.name}?';
    return AlertDialog(
      scrollable: true,
      // Narrow margins leave room for large text on small phones.
      insetPadding: const EdgeInsets.all(SpaceTokens.md),
      semanticLabel: title,
      title: Text(title),
      content: Text(
        'Os apelidos, o progresso e as sessões dos alunos desta turma serão '
        'apagados. Isso não pode ser desfeito.',
        style: theme.textTheme.bodyLarge,
      ),
      actions: [
        AppButton(
          label: 'Cancelar',
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        AppButton(
          label: 'Apagar',
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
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
