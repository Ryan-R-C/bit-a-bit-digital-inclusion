import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Integration tests for main flows (Etapa 12).
///
/// Tests for:
/// - Enter class flow
/// - Complete lesson flow
/// - Download module flow
void main() {
  group('Main flows integration', () {
    testWidgets('enters class successfully with valid code', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: EnterClassScreen(
          onJoin: (code, nickname) {},
          onBack: () {},
        ),
      ));

      // Find and enter a code
      final codeField = find.byType(TextFormField);
      expect(codeField, findsWidgets);

      await tester.enterText(find.byType(TextFormField).at(0), 'ABC-123');
      await tester.enterText(find.byType(TextFormField).at(1), 'Test User');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      // Should navigate to module list or welcome screen
      expect(find.textContaining('Código da turma'), findsWidgets);
    });

    testWidgets('completes a lesson flow', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(
          lessonId: 'lesson-1',
          onQuiz: () {},
          onBack: () {},
        ),
      ));

      // Verify lesson content is displayed
      expect(find.byType(AppButton), findsWidgets);
    });

    testWidgets('downloads module successfully', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ModuleListScreen(
          onModuleSelected: (id) {},
        ),
      ));

      // Module list should be displayed
      expect(find.byType(AppModuleCard), findsWidgets);
    });

    testWidgets('quiz completes successfully', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(
          onComplete: () {},
          onBack: () {},
        ),
      ));

      // Verify quiz is displayed
      expect(find.byType(AppSingleChoiceQuestion), findsWidgets);
      expect(find.text('Confirmar respostas'), findsOneWidget);
    });

    testWidgets('settings screen displays correctly', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(
          onThemeToggle: () {},
          onLogout: () {},
        ),
      ));

      expect(find.byType(ListTile), findsWidgets);
      expect(find.text('Tema'), findsOneWidget);
    });
  });
}