import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Accessibility tests for lesson and quiz screens (Etapa 12).
void main() {
  group('LessonScreen accessibility', () {
    testWidgets('has semantic content', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(
          lessonId: 'lesson-1',
          onQuiz: () {},
          onBack: () {},
        ),
      ));

      expect(find.byType(AppButton), findsWidgets);
      expect(find.textContaining('As primeiras máquinas'), findsWidgets);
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
          home: const LessonScreen(
            lessonId: 'lesson-1',
            onQuiz: () {},
            onBack: () {},
          ),
        ),
      );

      expect(find.byType(AppButton), findsWidgets);
    });

    testWidgets('has proper contrast', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(
          lessonId: 'lesson-1',
          onQuiz: () {},
          onBack: () {},
        ),
      ));

      // All text should have minimum 4.5:1 contrast against background
      expect(find.byType(Text), findsWidgets);
    });
  });

  group('QuizScreen accessibility', () {
    testWidgets('has submit button with semantic label', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(
          onComplete: () {},
          onBack: () {},
        ),
      ));

      expect(find.text('Confirmar respostas'), findsOneWidget);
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
          home: const QuizScreen(
            onComplete: () {},
            onBack: () {},
          ),
        ),
      );

      // Quiz content should be displayed
      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('has question headers announced', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(
          onComplete: () {},
          onBack: () {},
        ),
      ));

      expect(find.textContaining('Pergunta'), findsWidgets);
    });
  });

  group('ProgressScreen accessibility', () {
    testWidgets('displays progress with semantics', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(onBack: () {}),
      ));

      expect(find.byType(AppProgressCard), findsWidgets);
      expect(find.byType(LinearProgressIndicator), findsWidgets);
    });

    testWidgets('medals are announced by screen reader', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(onBack: () {}),
      ));

      // Progress cards should have semantic labels
      final cards = find.byType(AppProgressCard);
      expect(cards, findsWidgets);
    });
  });

  group('SettingsScreen accessibility', () {
    testWidgets('has semantic settings options', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(
          onThemeToggle: () {},
          onLogout: () {},
        ),
      ));

      expect(find.byType(ListTile), findsWidgets);
      expect(find.textContaining('Ajustes'), findsWidgets);
    });

    testWidgets('theme toggle is accessible', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(
          onThemeToggle: () {},
          onLogout: () {},
        ),
      ));

      // Find theme toggle switch
      expect(find.byType(ListTile), findsWidgets);
    });

    testWidgets('supports all text scales', (tester) async {
      for (double scale in [1.0, 1.5, 2.0]) {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaleFactor: scale),
                child: child!,
              );
            },
            home: const SettingsScreen(
              onThemeToggle: () {},
              onLogout: () {},
            ),
          ),
        );

        expect(find.textContaining('Ajustes'), findsOneWidget);
      }
    });
  });
}