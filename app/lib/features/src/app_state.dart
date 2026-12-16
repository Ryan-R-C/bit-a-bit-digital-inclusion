import 'package:flutter/material.dart';

/// Represents the different screens in the app flow.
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

/// App state managed by Riverpod.
///
/// Handles:
/// - Current screen
/// - Class code and nickname (for anonymous entry)
/// - Selected lesson/module
/// - Progress tracking (points, levels)
class AppState extends ChangeNotifier {
  AppScreen _currentScreen = AppScreen.welcome;

  AppScreen get currentScreen => _currentScreen;

  String? _classCode;
  String? _nickname;
  String? _selectedLessonId;

  String? get classCode => _classCode;
  String? get nickname => _nickname;
  String? get selectedLessonId => _selectedLessonId;

  // Progress tracking (simplified for now)
  int _totalPoints = 0;
  int get totalPoints => _totalPoints;

  int _level = 1;
  int get level => _level;

  List<String> _earnedMedals = [];
  List<String> get earnedMedals => List.unmodifiable(_earnedMedals);

  void goTo(AppScreen screen) {
    _currentScreen = screen;
    notifyListeners();
  }

  void goBack() {
    // Simple back navigation - in production use proper stack
    if (_currentScreen != AppScreen.welcome &&
        _currentScreen != AppScreen.enterClass) {
      _currentScreen = AppScreen.moduleList;
      notifyListeners();
    }
  }

  void setClassCode(String code) {
    _classCode = code;
    notifyListeners();
  }

  void setNickname(String name) {
    _nickname = name;
    notifyListeners();
  }

  void selectLesson(String lessonId) {
    _selectedLessonId = lessonId;
    notifyListeners();
  }

  void addPoints(int points) {
    _totalPoints += points;
    // Level up every 100 points
    final newLevel = (_totalPoints / 100).floor() + 1;
    if (newLevel > _level) {
      _level = newLevel;
    }
    notifyListeners();
  }

  void earnMedal(String medalId) {
    if (!_earnedMedals.contains(medalId)) {
      _earnedMedals.add(medalId);
      notifyListeners();
    }
  }

  /// Resets progress (for development/testing)
  void reset() {
    _currentScreen = AppScreen.welcome;
    _classCode = null;
    _nickname = null;
    _selectedLessonId = null;
    _totalPoints = 0;
    _level = 1;
    _earnedMedals = [];
    notifyListeners();
  }
}

/// Riverpod provider for app state.
final appStateProvider = ChangeNotifierProvider<AppState>((ref) {
  return AppState();
});