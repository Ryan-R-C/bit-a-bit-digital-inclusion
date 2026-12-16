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
        home: EnterClassScreen(),
      ));

      // Find and enter a code
      final codeField = find.byType(TextFormField);
      expect(codeField, findsOneWidget);

      await tester.enterText(codeField, 'ABC-123');
      await tester.tap(find.text('Entrar'));
      await tester.pumpAndSettle();

      // Should navigate to welcome screen or module list
      expect(find.textContaining('Bem-vindo'), findsWidgets);
    });

    testWidgets('completes a lesson flow', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(
          lessonId: 'lesson-1',
        ),
      ));

      // Verify lesson content is displayed
      expect(find.byType(QuizScreen), findsWidgets);
    });

    testWidgets('downloads module successfully', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ModuleListScreen(),
      ));

      // Select a module
      await tester.tap(find.text('História da Computação'));
      await tester.pumpAndSettle();

      // Verify download starts
      expect(find.byType(LinearProgressIndicator), findsWidgets);
    });
  });
}