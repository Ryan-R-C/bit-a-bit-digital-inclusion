import 'package:design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen students see when opening the app.
/// Displays the logo/name, an introductory image, and a "Join class" button
/// that navigates to the class entry screen.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({required this.onEnterClass, super.key});

  final VoidCallback onEnterClass;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Tela de boas-vindas',
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 500;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // App logo / title
                    const SizedBox(height: 24),
                    Center(
                      child: Semantics(
                        header: true,
                        label: 'Bit a Bit',
                        child: Text(
                          'Bit a Bit',
                          style: Theme.of(context).textTheme.displayMedium,
                        ),
                      ),
                    ),
                    const SizedBox(height: 48),

                    // Illustrative image (placeholder for now)
                    if (isWide)
                      Center(
                        child: Semantics(
                          label: 'Ilustração de computação',
                          child: SizedBox(
                            width: 300,
                            height: 200,
                            child: Icon(
                              Icons.computer,
                              size: 120,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(
                        height: 150,
                        child: Center(
                          child: Semantics(
                            label: 'Ilustração de computação',
                            child: Icon(
                              Icons.computer,
                              size: 120,
                            ),
                          ),
                        ),
                      ),

                    const SizedBox(height: 48),

                    // Description text
                    Semantics(
                      label: 'Descrição: Aprenda computação de forma lúdica e acessível. Lições curtas, quizzes e recompensas.',
                      child: Text(
                        'Aprenda computação de forma lúdica e acessível.\n'
                        'Lições curtas, quizzes e recompensas.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),

                    const SizedBox(height: 48),

                    // Primary call-to-action button
                    Semantics(
                      button: true,
                      label: 'Entrar na turma',
                      child: AppButton(
                        label: 'Entrar na turma',
                        icon: Icons.school,
                        onPressed: onEnterClass,
                      ),
                    ),
                  ],
                ),
              );
            },
        ),
      ),
    );
  }
}