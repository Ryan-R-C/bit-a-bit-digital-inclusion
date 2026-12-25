import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

import '../data/teacher_gateway.dart';

/// The new class's code, large enough to show to the students (RN-37).
class ClassCodeScreen extends StatelessWidget {
  const ClassCodeScreen(this.teacherClass, {super.key});

  final TeacherClass teacherClass;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final code = teacherClass.code;
    return Scaffold(
      body: SafeArea(
        child: Center(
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
                      'Turma criada',
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.xs),
                  Text(teacherClass.name, style: theme.textTheme.titleMedium),
                  const SizedBox(height: SpaceTokens.xl),
                  // Spelled out, so "ABC" is not read as a word.
                  Semantics(
                    container: true,
                    label:
                        'Código da turma: ${code.value.split('').join(', ')}',
                    excludeSemantics: true,
                    // Shrinks to the width of the screen, never cut or
                    // broken in two lines.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        code.display,
                        softWrap: false,
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 72,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: SpaceTokens.xl),
                  Text(
                    'Mostre ou dite este código para os alunos entrarem na '
                    'turma.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: SpaceTokens.lg),
                  AppButton(
                    label: 'Voltar para suas turmas',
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
