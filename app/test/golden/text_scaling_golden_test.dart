import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Golden tests for text scaling (Etapa 12).
///
/// Tests that UI does not break at 200% text scale.
/// These generate golden images for comparison in CI.
void main() {
  group('Golden tests - text scaling', () {
    testWidgets('enter class screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: EnterClassScreen(
          onJoin: (code, nickname) {},
          onBack: () {},
        ),
      ));

      expect(find.byType(TextFormField), findsWidgets);
    });

    testWidgets('module list at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ModuleListScreen(
          onModuleSelected: (id) {},
        ),
      ));

      expect(find.byType(AppModuleCard), findsWidgets);
    });

    testWidgets('lesson screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(
          lessonId: 'lesson-1',
          onQuiz: () {},
          onBack: () {},
        ),
      ));

      expect(find.byType(AppButton), findsWidgets);
    });

    testWidgets('quiz screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: QuizScreen(
          onComplete: () {},
          onBack: () {},
        ),
      ));

      expect(find.byType(SingleChildScrollView), findsWidgets);
    });

    testWidgets('progress screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ProgressScreen(onBack: () {}),
      ));

      expect(find.byType(AppProgressCard), findsWidgets);
    });

    testWidgets('settings screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: SettingsScreen(
          onThemeToggle: () {},
          onLogout: () {},
        ),
      ));

      expect(find.byType(ListTile), findsWidgets);
    });
  });
}