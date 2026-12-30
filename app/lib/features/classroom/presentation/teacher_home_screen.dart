import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'class_dates.dart';
import 'class_screen.dart';
import 'create_class_screen.dart';
import 'problem_message.dart';
import 'teacher_classes.dart';
import 'teacher_session.dart';

/// Where a teacher lands (RN-36, RN-38).
class TeacherHomeScreen extends ConsumerStatefulWidget {
  const TeacherHomeScreen({super.key});

  @override
  ConsumerState<TeacherHomeScreen> createState() => _TeacherHomeScreenState();
}

class _TeacherHomeScreenState extends ConsumerState<TeacherHomeScreen> {
  /// The name of the class just deleted, until the teacher moves on.
  String? _deleted;

  void _refresh() {
    ref
      ..invalidate(teacherClassesProvider)
      ..invalidate(expiryWarningsProvider);
  }

  /// Opens the create screen and reloads the list if a class was created.
  Future<void> _createClass() async {
    setState(() => _deleted = null);
    final created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(builder: (context) => const CreateClassScreen()),
    );
    if ((created ?? false) && mounted) _refresh();
  }

  /// Opens a class, which pops with its name if it was deleted.
  Future<void> _openClass(TeacherClass teacherClass) async {
    setState(() => _deleted = null);
    final deleted = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (context) => ClassScreen(teacherClass),
      ),
    );
    if (deleted != null && mounted) setState(() => _deleted = deleted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final classes = ref.watch(teacherClassesProvider);
    // The list does not wait for the warnings, nor fail with them.
    final warnings = ref.watch(expiryWarningsProvider).value ?? const {};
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
                      'Suas turmas',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  if (_deleted case final name?) ...[
                    DoneMessage('A turma $name foi apagada.'),
                    const SizedBox(height: SpaceTokens.md),
                  ],
                  ...switch (classes) {
                    AsyncValue(isLoading: true) => [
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
                      AppButton(label: 'Tentar de novo', onPressed: _refresh),
                    ],
                    AsyncValue(value: final list?) when list.isNotEmpty => [
                      for (final one in list)
                        _ClassCard(
                          one,
                          daysLeft: warnings[one.id],
                          onTap: () => _openClass(one),
                        ),
                    ],
                    _ => [
                      Text(
                        'Você ainda não tem turmas.',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  },
                  // Not while the list is loading or could not be read.
                  if (classes case AsyncData(isLoading: false)) ...[
                    const SizedBox(height: SpaceTokens.md),
                    AppButton(label: 'Criar turma', onPressed: _createClass),
                  ],
                  const SizedBox(height: SpaceTokens.lg),
                  AppButton(
                    label: 'Sair',
                    variant: AppButtonVariant.outlined,
                    onPressed: () =>
                        ref.read(teacherSessionProvider.notifier).signOut(),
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

/// One class: a button that opens it.
class _ClassCard extends StatelessWidget {
  const _ClassCard(
    this.teacherClass, {
    required this.daysLeft,
    required this.onTap,
  });

  final TeacherClass teacherClass;

  /// Null unless the class is deleted soon.
  final int? daysLeft;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SpaceTokens.md),
      child: CardShell(
        background: scheme.surfaceContainer,
        border: scheme.outline,
        onTap: onTap,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(teacherClass.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: SpaceTokens.xs),
                  Text(
                    'Código: ${teacherClass.code.display}',
                    style: theme.textTheme.bodyLarge,
                  ),
                  Text(
                    'Termina em ${formatDay(teacherClass.endsOn)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (daysLeft case final days?) ...[
                    const SizedBox(height: SpaceTokens.xs),
                    ExpiryWarning(days),
                  ],
                ],
              ),
            ),
            const SizedBox(width: SpaceTokens.xs),
            Icon(Icons.chevron_right, color: scheme.primary),
          ],
        ),
      ),
    );
  }
}
