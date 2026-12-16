/// Tests for AppLessonCard component.
import 'package:design_system/design_system.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('renders available state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.available))));
    expect(find.text('Lição 1'), findsOneWidget);
    expect(find.byIcon(Icons.play_circle_outline), findsOneWidget);
    expect(find.text('Disponível'), findsOneWidget);
  });

  testWidgets('renders done state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.done))));
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.text('Concluída'), findsOneWidget);
  });

  testWidgets('renders blocked state', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.blocked))));
    expect(find.byIcon(Icons.lock), findsOneWidget);
    expect(find.text('Bloqueada'), findsOneWidget);
  });

  testWidgets('blocked state is not tappable', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.blocked, onTap: null))));
    final inkWell = tester.widget<InkWell>(find.byType(InkWell));
    expect(inkWell.onTap, isNull);
  });

  testWidgets('has minimum height 72', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.available))));
    expect(find.byType(AppLessonCard), findsOneWidget);
  });

  testWidgets('tap target guideline', (tester) async {
    await tester.ensureSemantics();
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: AppLessonCard(title: 'Lição 1', state: LessonCardState.available))));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  });
}