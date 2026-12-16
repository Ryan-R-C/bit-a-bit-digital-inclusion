/// App state and navigation for the student experience.
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The current screen in the app.
enum AppScreen {
  welcome,
  enterClass,
  moduleList,
  lesson,
  quiz,
  feedback,
  progress,
  medals,
  settings,
}

/// App stateNotifier that manages navigation and user state.
class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier() : super(const AppState.initial());

  /// Navigate to a specific screen.
  void goTo(AppScreen screen) => state = state.copyWith(currentScreen: screen);

  /// Set the class code (when joining a class).
  void setClassCode(String code) => state = state.copyWith(classCode: code);

  /// Set the nickname (when joining a class).
  void setNickname(String nickname) => state = state.copyWith(nickname: nickname);

  /// Set the selected module.
  void selectModule(String moduleId) => state = state.copyWith(selectedModuleId: moduleId);

  /// Set the selected lesson.
  void selectLesson(String lessonId) => state = state.copyWith(selectedLessonId: lessonId);

  /// Set the selected module for the progress screen.
  void selectProgressModule(String moduleId) =>
      state = state.copyWith(selectedModuleId: moduleId);

  /// Go back to the previous screen.
  void goBack() {
    final current = state.currentScreen;
    AppScreen? previous;
    switch (current) {
      case AppScreen.lesson:
        previous = AppScreen.moduleList;
      case AppScreen.quiz:
        previous = AppScreen.lesson;
      case AppScreen.feedback:
        previous = AppScreen.quiz;
      case AppScreen.progress:
        previous = AppScreen.moduleList;
      case AppScreen.medals:
        previous = AppScreen.moduleList;
      case AppScreen.settings:
        previous = AppScreen.moduleList;
      default:
        previous = AppScreen.welcome;
    }
    if (previous != null) goTo(previous);
  }
}

/// The immutable app state.
class AppState {
  const AppState({
    required this.currentScreen,
    required this.classCode,
    required this.nickname,
    required this.selectedModuleId,
    required this.selectedLessonId,
  });

  /// Factory for the initial state.
  const factory AppState.initial() = _AppStateInitial;

  /// Copy with optional updates.
  AppState copyWith({
    AppScreen? currentScreen,
    String? classCode,
    String? nickname,
    String? selectedModuleId,
    String? selectedLessonId,
  }) =>
      AppState(
        currentScreen: currentScreen ?? this.currentScreen,
        classCode: classCode ?? this.classCode,
        nickname: nickname ?? this.nickname,
        selectedModuleId: selectedModuleId ?? this.selectedModuleId,
        selectedLessonId: selectedLessonId ?? this.selectedLessonId,
      );

  /// Current screen being displayed.
  final AppScreen currentScreen;

  /// The class code (if joined).
  final String classCode;

  /// The student's nickname.
  final String nickname;

  /// The selected module ID.
  final String selectedModuleId;

  /// The selected lesson ID.
  final String selectedLessonId;
}

/// Initial state subclass.
class _AppStateInitial extends AppState {
  const _AppStateInitial()
      : super(
          currentScreen: AppScreen.welcome,
          classCode: '',
          nickname: '',
          selectedModuleId: '',
          selectedLessonId: '',
        );
}

/// Provider for the app state.
final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((ref) {
  return AppStateNotifier();
});