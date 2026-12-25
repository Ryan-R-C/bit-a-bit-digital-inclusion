import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';
import 'class_dates.dart';
import 'class_screen.dart';
import 'create_class_screen.dart';
import 'problem_message.dart';
import 'teacher_session.dart';

/// The signed-in teacher's classes. A stored account that turns out not to be
/// a teacher's is signed out.
final _classesProvider = FutureProvider.autoDispose<List<TeacherClass>>(
  (ref) async {
    final gateway = ref.watch(teacherGatewayProvider)!;
    if (!await gateway.isTeacher()) {
      await ref.read(teacherSessionProvider.notifier).signOut();
      return const [];
    }
    return gateway.classes();
  },
  // The screen says it failed and offers to try again.
  retry: (retryCount, error) => null,
);

/// Opens the create screen and reloads the list if a class was created.
Future<void> _createClass(BuildContext context, WidgetRef ref) async {
  final created = await Navigator.of(context).push<bool>(
    MaterialPageRoute<bool>(builder: (context) => const CreateClassScreen()),
  );
  if (created ?? false) ref.invalidate(_classesProvider);
}

/// Where a teacher lands (RN-36, RN-38).
class TeacherHomeScreen extends ConsumerWidget {
  const TeacherHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final classes = ref.watch(_classesProvider);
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
                      AppButton(
                        label: 'Tentar de novo',
                        onPressed: () => ref.invalidate(_classesProvider),
                      ),
                    ],
                    AsyncValue(value: final list?) when list.isNotEmpty => [
                      for (final one in list) _ClassCard(one),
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
                    AppButton(
                      label: 'Criar turma',
                      onPressed: () => _createClass(context, ref),
                    ),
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
  const _ClassCard(this.teacherClass);

  final TeacherClass teacherClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: SpaceTokens.md),
      child: CardShell(
        background: scheme.surfaceContainer,
        border: scheme.outline,
        onTap: () => Navigator.of(context).push<void>(
          MaterialPageRoute<void>(
            builder: (context) => ClassScreen(teacherClass),
          ),
        ),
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
