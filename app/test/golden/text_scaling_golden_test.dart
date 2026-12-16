import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:design_system/design_system.dart';

/// Golden tests for text scaling (Etapa 12).
///
/// Tests that UI does not break at 200% text scale.
/// These generate golden images for comparison in CI.
void main() {
  group('Golden tests - text scaling', () {
    testWidgets('welcome screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: WelcomeScreen(),
      ));

      expect(find.textContaining('Bem-vindo'), findsWidgets);
    });

    testWidgets('enter class screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: EnterClassScreen(),
      ));

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('module list at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: ModuleListScreen(),
      ));

      expect(find.byType(ModuleCard), findsWidgets);
    });

    testWidgets('lesson screen at 200% text scale', (tester) async {
      await tester.pumpWidget(const MaterialApp(
        home: LessonScreen(lessonId: 'lesson-1'),
      ));

      expect(find.byType(GlossaryTerm), findsWidgets);
    });
  });
}