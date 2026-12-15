/// Tests for AppMedal component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders earned medal', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppMedal(kind: MedalKind.moduleCompleted, state: MedalState.earned))));
    expect(find.text('Módulo concluído'), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('renders locked medal', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppMedal(kind: MedalKind.moduleCompleted, state: MedalState.locked))));
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
    expect(find.byIcon(Icons.emoji_events), findsNothing);
  });

  testWidgets('renders lessonPerfect kind', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppMedal(kind: MedalKind.lessonPerfect, state: MedalState.earned))));
    expect(find.text('Lição com 100%'), findsOneWidget);
  });

  testWidgets('renders narration kind', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppMedal(kind: MedalKind.narration, state: MedalState.earned))));
    expect(find.text('Narração'), findsOneWidget);
  });

  testWidgets('shows description', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppMedal(kind: MedalKind.moduleCompleted, state: MedalState.earned, description: 'Módulo 1'))));
    expect(find.text('Módulo 1'), findsOneWidget);
  });
}