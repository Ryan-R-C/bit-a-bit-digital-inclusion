import 'package:app/app_state.dart' as new_app_state;
import 'package:app/features/classroom/presentation/enter_class_screen.dart';
import 'package:app/features/feedback/presentation/feedback_screen.dart';
import 'package:app/features/lessons/ui/lesson_screen.dart';
import 'package:app/features/medals/presentation/medals_screen.dart';
import 'package:app/features/modules/presentation/module_list_screen.dart';
import 'package:app/features/onboarding/presentation/welcome_screen.dart';
import 'package:app/features/progress/presentation/progress_screen.dart';
import 'package:app/features/quiz/presentation/quiz_screen.dart';
import 'package:app/features/settings/presentation/settings_screen.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Provisional name: decision 12 is open (CLAUDE.md).
const appTitle = 'Inclusão Digital (provisório)';

/// Debug-only catalog page gate.
///
/// Enable with: `flutter run --dart-define=DESIGN_CATALOG=true`
///
/// In release mode, the flag is false and the catalog is never shown.
bool _showCatalog = const bool.fromEnvironment('DESIGN_CATALOG');

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_showCatalog) {
      return MaterialApp(
        title: appTitle,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const CatalogPage(),
      );
    }

    return MaterialApp(
      title: appTitle,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: const MainScaffold(),
    );
  }
}

/// Main scaffold that handles navigation based on app state.
class MainScaffold extends ConsumerWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(new_app_state.appStateProvider);

    return Semantics(
      label: 'Tela principal com navegação entre módulos',
      child: Scaffold(
        body: _buildBody(context, ref, state),
        bottomNavigationBar: AppNavigationBar(
          currentIndex: _screenToIndex(state.currentScreen),
          onDestinationSelected: (index) {
            ref
                .read(new_app_state.appStateProvider.notifier)
                .goTo(_indexToScreen(index));
          },
        ),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    new_app_state.AppState state,
  ) {
    switch (state.currentScreen) {
      case new_app_state.AppScreen.welcome:
        return WelcomeScreen(
          onEnterClass: () => ref
              .read(new_app_state.appStateProvider.notifier)
              .goTo(new_app_state.AppScreen.enterClass),
        );

      case new_app_state.AppScreen.enterClass:
        return EnterClassScreen(
          onJoin: (code, nickname) {
            ref.read(new_app_state.appStateProvider.notifier).setClassCode(code);
            ref.read(new_app_state.appStateProvider.notifier).setNickname(nickname);
            ref
                .read(new_app_state.appStateProvider.notifier)
                .goTo(new_app_state.AppScreen.moduleList);
          },
          onBack: () =>
              ref.read(new_app_state.appStateProvider.notifier).goBack(),
        );

      case new_app_state.AppScreen.moduleList:
        return ModuleListScreen(
          onModuleSelected: (moduleId) {
            ref.read(new_app_state.appStateProvider.notifier).selectModule(moduleId);
            ref
                .read(new_app_state.appStateProvider.notifier)
                .goTo(new_app_state.AppScreen.lesson);
          },
          onProgress: () =>
              ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.progress),
        );

      case new_app_state.AppScreen.lesson:
        return LessonScreen(
          lessonId: state.selectedLessonId,
          onQuiz: () =>
              ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.quiz),
          onBack: () =>
              ref.read(new_app_state.appStateProvider.notifier).goBack(),
        );

      case new_app_state.AppScreen.quiz:
        return QuizScreen(
          onComplete: () =>
              ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.feedback),
          onBack: () =>
              ref.read(new_app_state.appStateProvider.notifier).goBack(),
        );

      case new_app_state.AppScreen.feedback:
        return FeedbackScreen(
          correctCount: 1,
          totalCount: 2,
          results: [],
          onRetry: () =>
              ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.quiz),
          onContinue: () =>
              ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.moduleList),
        );

      case new_app_state.AppScreen.progress:
        // Show progress in a modal or as part of module list
        // For now, redirect to module list with progress indicator
        ref.read(new_app_state.appStateProvider.notifier).goTo(new_app_state.AppScreen.moduleList);
        return const SizedBox.shrink();

      case new_app_state.AppScreen.medals:
        return MedalsScreen(
          onTapMedal: (medalId) {},
        );

      case new_app_state.AppScreen.settings:
        return SettingsScreen(
          onThemeToggle: () {},
          onLogout: () {},
        );
    }
  }

  // Maps app screens to navigation bar indices (0-2)
  int _screenToIndex(new_app_state.AppScreen screen) => switch (screen) {
        new_app_state.AppScreen.welcome => 0,
        new_app_state.AppScreen.enterClass => 0,
        new_app_state.AppScreen.moduleList => 0,
        new_app_state.AppScreen.lesson => 0,
        new_app_state.AppScreen.quiz => 0,
        new_app_state.AppScreen.feedback => 0,
        new_app_state.AppScreen.progress => 0,
        new_app_state.AppScreen.medals => 1,
        new_app_state.AppScreen.settings => 2,
      };

  // Maps navigation index to app screen
  new_app_state.AppScreen _indexToScreen(int index) => switch (index) {
        0 => new_app_state.AppScreen.moduleList,
        1 => new_app_state.AppScreen.medals,
        2 => new_app_state.AppScreen.settings,
        _ => new_app_state.AppScreen.moduleList,
      };
}

/// Simple catalog page showing design system components for development.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catálogo de Componentes')),
      body: ListView(
        children: const [
          ListTile(title: Text('Welcome Screen')),
          ListTile(title: Text('Enter Class Screen')),
          ListTile(title: Text('Module List Screen')),
          ListTile(title: Text('Lesson Screen')),
          ListTile(title: Text('Quiz Screen')),
          ListTile(title: Text('Feedback Screen')),
          ListTile(title: Text('Progress Screen')),
          ListTile(title: Text('Medals Screen')),
          ListTile(title: Text('Settings Screen')),
        ],
      ),
    );
  }
}