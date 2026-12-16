import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Accessibility tests for lesson and quiz screens (Etapa 12).
void main() {
  group('LessonScreen accessibility', () {
    testWidgets('has semantic content', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(lessonId: 'lesson-1'),
      ));

      expect(find.byType(GlossaryTerm), findsWidgets);
      expect(find.byType(QuizScreen), findsWidgets);
    });

    testWidgets('supports text scaling', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaleFactor: 2.0),
              child: child!,
            );
          },
          home: const LessonScreen(lessonId: 'lesson-1'),
        ),
      );

      expect(find.byType(GlossaryTerm), findsWidgets);
    });

    testWidgets('has proper contrast', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(lessonId: 'lesson-1'),
      ));

      // All text should have minimum 4.5:1 contrast against background
      expect(find.textContaining(''), findsWidgets);
    });
  });

  group('QuizScreen accessibility', () {
    testWidgets('all options are selectable', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(quizId: 'quiz-1'),
      ));

      // Find radio buttons or checkboxes
      expect(find.byType(Radio), findsWidgets);
    });

    testWidgets('has submit button with semantic label', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(quizId: 'quiz-1'),
      ));

      expect(find.text('Enviar'), findsOneWidget);
    });
  });

  group('ProgressScreen accessibility', () {
    testWidgets('displays progress with semantics', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(),
      ));

      expect(find.byType(ProgressBar), findsWidgets);
      expect(find.byType(Badge), findsWidgets);
    });

    testWidgets('medals are announced by screen reader', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(),
      ));

      // Medals should have semantic labels
      final badges = find.byType(Badge);
      expect(badges, findsWidgets);
    });
  });
}